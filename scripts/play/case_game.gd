extends "res://scripts/play/at_table.gd"
const Rule=preload("res://scripts/play/bag_tiles.gd")
const STUFF=["Album","Coat","Cloth","Eggs","LunchTin","PencilTin"]
const CELL=.151
const TURN=["画夹先躺下，剩下的都好放。","衣袖底下空着一块。横着放，竖着放，都行。","毛巾里包着件没缝完的白褂。","这三个煮得轻。底下那三个我妈要带。","你抬抬。特别轻，是不是？","最短的铅笔，我舍不得削了。"]
var rules=Rule.new()
var held=0
var tile=Vector2i.ZERO
var facing=0
var dragging=false
var start=Vector2.ZERO
var moving=false
var pointer=Vector2.ZERO
var turned=false
var lid=-1.

func setup(g,yard,on):
	if on and not root:
		load_table(yard,g.room.load_set("CanvasCase07"),yard.TABLE)
		var label=g.room.ink("行李签    第 17 号\n吴秋兰   陈小满",.0,-.025,.315,.032,"462f20",.0,PI*.5,parts.Cover)
		label.font=g.ui.press.hand
	if root:root.visible=on

func present(data,playing):
	rules.clear()
	if data:rules.state=data.duplicate()
	held=0
	lid=-1.
	arrange()
	if not playing and data:parts.Cover.rotation.x=.0

func begin(g):
	view_table(g)
	cancel_press()
	present([],true)
	angle(g)
	select(0)
	time_left=.0

func cancel_press():
	if moving:arrange()
	dragging=false
	moving=false

func angle(g):
	var next=view.get_viewport().get_visible_rect().size
	if extent==next:return
	extent=next
	var center=root.global_position
	var fov=maxf(43.5,rad_to_deg(2.*atan(.693/maxf(extent.aspect(),.6))))
	g.hold_view(center+Vector3(.0,-.056,.446),center+Vector3(.0,.031,.021),fov)

func place(k,code):
	var v=Vector2(Rule.corner(code))+.5*Vector2(rules.size_of(k,Rule.turn_of(code)))
	var pt=(v-Vector2(2.5,1.5))*CELL
	return Vector3(pt.x,.064,pt.y)

func side(k):
	return Vector3(-.652 if k<3 else .65,.003,-.279+(k%3)*.27)

func arrange():
	parts.Cover.rotation.x=-1.855
	for k in Rule.COUNT:
		var piece=parts[STUFF[k]]
		var code=rules.state[k]
		piece.scale=Vector3.ONE*(.586 if code==-1 else 1.)
		piece.rotation.y=(-.097+.061*k) if code==-1 else -Rule.turn_of(code)*PI*.5
		piece.position=side(k) if code==-1 else place(k,code)
		piece.visible=true

func finished():
	return rules.lap(rules.state)

func code_now():
	return Rule.encode(tile,facing)

func select(k,keep=true):
	held=k
	var code=rules.state[k]
	if code<0:
		facing=0
		tile=Vector2i.ZERO
		for c in rules.codes[k]:
			if rules.fits(k,c):
				facing=Rule.turn_of(c)
				tile=Rule.corner(c)
				break
	else:
		tile=Rule.corner(code)
		facing=Rule.turn_of(code)
	turned=false
	if keep:brief("陈小满    "+TURN[k])

func rotate(g):
	if finished()>=0:return
	facing=(facing+1)%4
	tile=rules.bound(held,tile,facing)
	turned=true
	if moving:lift(pointer)
	g.snd.fx("paper",-18.,1.172)

func shift(delta):
	tile=rules.bound(held,tile+delta,facing)
	turned=true
	time_left=.0

func hover(xz):
	var units=Vector2(xz.x,xz.z)/CELL+Vector2(2.5,1.5)-.5*Vector2(rules.size_of(held,facing))
	tile=rules.bound(held,Vector2i(units.round()),facing)
	turned=true

func lift(p):
	pointer=p
	var spot=desk(p,.064)
	if inside(spot):hover(spot)
	var piece=parts[STUFF[held]]
	var q=desk(p,.174)
	var size=.736
	if inside(spot):
		q=place(held,code_now())
		size=.893
	piece.position=Vector3(clampf(q.x,-.781,.781),.168,clampf(q.z,-.377,.409))
	piece.rotation.y=-facing*PI*.5-.041
	piece.scale=Vector3.ONE*size

func put(g,code):
	if code!=-1 and not rules.fits(held,code):
		brief("远然    压着别的东西了。挪一下，或者按 R 转个向。")
		g.snd.fx("key",-19.,.669)
		return
	if not rules.put(held,code):return
	g.snd.fx("paper",-12.,.721+.067*held)
	arrange()
	var next=held
	if code!=-1:
		for i in range(1,Rule.COUNT+1):
			var k=(held+i)%Rule.COUNT
			if rules.state[k]==-1:
				next=k
				break
	select(next,false)
	time_left=.0
	if finished()<0 and rules.occupied(rules.state)==Rule.FULL:
		brief("陈小满    画夹和外套都得搁进去。把小件倒腾出来一件试试。")

func assist(g,all):
	if finished()>=0:return
	var out=rules.guide()
	if out.is_empty():return
	var k=out[0]
	var done=rules.keep(rules.closest()) if all else rules.put(k,out[1])
	if not done:return
	g.snd.fx("paper",-10.,.976)
	arrange()
	select(rules.state.find(-1),false)
	if not all:
		var word="先把"+Rule.NAMES[k]+"拿出来。" if out[1]==-1 else Rule.NAMES[k]+"放在这儿。"
		brief("陈小满    "+word,1.6)

func undo(g):
	if not rules.undo():return
	lid=-1.
	g.snd.fx("paper",-13.,1.177)
	arrange()
	var next=rules.state.find(-1)
	select(next if next>=0 else 0,false)
	time_left=.0

func swap_out(g,k):
	var out=finished()
	if k in [0,1]:
		brief("陈小满    就让画夹和外套待在里面吧。")
		return
	if not rules.change(k):return
	assert(out>=0)
	g.snd.fx("paper",-12.,.87+k*.071)
	arrange()
	select(k,false)
	time_left=.0

func which(p):
	var label=which_label(p)
	if label>=0 and rules.state[label]<0:return label
	var hit=desk(p,.064)
	if absf(hit.x)<CELL*2.5 and absf(hit.z)<CELL*1.5:
		var cell=Vector2i((Vector2(hit.x,hit.z)/CELL+Vector2(2.5,1.5)).floor())
		return rules.involved(Rule.index(cell))
	hit=desk(p,.038)
	for i in Rule.COUNT:
		if rules.state[i]>=0:continue
		var local=hit-side(i)
		if absf(local.x)<.184 and absf(local.z)<.139:return i
	return -1

func inside(q):
	return absf(q.x)<.435 and absf(q.z)<.278

func handle(g,ev,click):
	var p=ev.position
	if ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_RIGHT and ev.pressed:
		if finished()>=0:undo(g)
		else:rotate(g)
		return
	if finished()>=0:
		if not click:return
		var k=which(p)
		if k>=0:swap_out(g,k)
		elif p.y>extent.y*.808:seal(g)
		return
	var pos=desk(p,.064)
	if click:
		var k=which(p)
		if k>=0:
			select(k)
			start=p
			moving=false
			dragging=true
		elif inside(pos):
			hover(pos)
			put(g,code_now())
		return
	if not dragging:return
	if ev is InputEventMouseMotion and start.distance_to(p)>6.:
		moving=true
		lift(p)
	if ev is InputEventMouseButton and not ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT:
		if moving or start.distance_to(p)>6.:
			if inside(pos):
				hover(pos)
				put(g,code_now())
			elif rules.state[held]!=-1:put(g,-1)
		elif rules.state[held]!=-1:put(g,-1)
		cancel_press()

func seal(g):
	cancel_press()
	g.snd.fx("paper",-13.,.576)
	lid=.0

func input(g,ev,key,click):
	if key==KEY_X:
		g.read.erase("pack_bag")
		cancel_press()
		present([],false)
		back(g,["陈小满|行，先放着。一会儿它又得自己鼓起来。"])
		return
	if key in [KEY_Z,KEY_BACKSPACE]:
		cancel_press()
		undo(g)
		return
	if lid>=.0:return
	if ev is InputEventMouse:
		handle(g,ev,click)
		return
	if not key:return
	if key==KEY_R and moving:
		rotate(g)
		return
	cancel_press()
	var out=finished()
	var take=key-KEY_1 if key>=KEY_1 and key<=KEY_6 else -1
	if out>=0:
		if key in [KEY_ENTER,KEY_KP_ENTER,KEY_E]:seal(g)
		elif take>=0:swap_out(g,take)
		elif key in [KEY_TAB,KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:swap_out(g,2+posmod(out-2+(-1 if key in [KEY_LEFT,KEY_A] else 1),4))
		return
	if key==KEY_TAB:select((held+1)%Rule.COUNT)
	if take>=0:select(take)
	match key:
		KEY_R:rotate(g)
		KEY_A,KEY_LEFT:shift(Vector2i.LEFT)
		KEY_S,KEY_DOWN:shift(Vector2i.DOWN)
		KEY_D,KEY_RIGHT:shift(Vector2i.RIGHT)
		KEY_W,KEY_UP:shift(Vector2i.UP)
		KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:put(g,-1 if rules.state[held]>=0 and not turned else code_now())
		KEY_H,KEY_F:assist(g,key==KEY_F)

func step(g,dt):
	angle(g)
	time_left-=dt
	if lid<.0:return
	var last=lid
	lid+=dt
	parts.Cover.rotation.x=-1.855*(1.-smoothstep(.0,.514,lid))
	if last<.469 and lid>=.469:g.snd.fx("key",-10.,.753)
	if lid>=.793:
		var out=finished()
		var data=rules.state.duplicate()
		g.read.coach_case=data
		present(data,false)
		back(g,g.station.ON_KNEES[out-2])

func cursor(u):
	var code=code_now()
	var tint=Gold if rules.fits(held,code) else Red
	var size=Vector2(.064,.063)
	for delta in rules.parts[held][facing][1]:
		var at=(Vector2(tile+delta)-Vector2(2.,1.))*CELL
		var outline=PackedVector2Array()
		for d in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
			var xz=at+size*d
			outline.append(point(Vector3(xz.x,.077,xz.y)))
		u.draw_colored_polygon(outline,Color(tint,.265))
		outline.append(outline[0])
		u.draw_polyline(outline,Color(.11,.086,.036,.511),4.,true)
		u.draw_polyline(outline,tint,1.77,true)

func draw(u):
	labels.clear()
	if lid>=.0:return
	var out=finished()
	if out<0 and (not moving or inside(desk(pointer,.064))):cursor(u)
	for k in Rule.COUNT:
		if rules.state[k]>=0:continue
		var p=point(side(k)+Vector3(.0,.035,.126))
		tag(u,str(k+1)+"  "+Rule.NAMES[k],p,Gold if k==held else Ivory,k)
	var words="陈小满    画夹跟外套装进去，给我留一件抱着。"
	var keys="1 至 6 拿    拖进箱里或方向键挪    R 转    空格放回或装好    Z 撤销    H 帮一步    F 一起装    X 歇会"
	if time_left>.0:words=tip
	if out>=0:
		words="陈小满    那我就在车上抱着"+Rule.NAMES[out]+"。"
		keys="点一件或按 ← → 换    E 合箱    Z 撤销    X 先不装"
		if time_left>.0:words=tip
	elif moving and not inside(desk(pointer,.064)):
		words="远然    松手，先把"+Rule.NAMES[held]+"搁在桌上。"
	elif turned:
		words="远然    "+Rule.NAMES[held]+("正好。" if rules.fits(held,code_now()) else "压着别的东西了。")
	foot(u,words,keys,out>=0)
