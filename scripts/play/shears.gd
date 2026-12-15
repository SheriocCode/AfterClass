extends RefCounted
const Paper=preload("res://scripts/play/rosette.gd")
const Linen=Color("f6e6c7")
const Peach=Color("ffcd8a")
const Shale=Color("b0c3b8")
const Ink=Color("201d1a")
const Edge=Color("ffba8a")
const OPEN=Rect2(336,197,312,82)
const PASTE=Rect2(351,291,313,78)
const DEMO=Rect2(-668,196,338,78)
const UNDO=Rect2(-668,289,338,78)
const AREA=Rect2(-367,-274,598,521)
const MID=Vector2(-38,-6)
const FOLD=Vector2(-275,-223)
const SIZE=433.
const RADIUS=222.
var code=[]
var old=[]
var chosen=4
var unfolded=false
var turning=.0
var time=.0
var last=-1
var pressed=false
var drag_value=-1
var scraps=[]
var profile=PackedVector2Array()
var example=0
var previous=[]
var hint=""
var left=.0
var knots=[]
var unchanged=true

func begin(g):
	code=Paper.ZERO.duplicate()
	old.clear()
	scraps.clear()
	unfolded=false
	chosen=4
	time=.0
	turning=.0
	pressed=false
	last=-1
	drag_value=-1
	example=0
	hint=""
	left=.0
	previous=[g.player.position,g.player.rotation.y,g.eye.rotation.x,g.eye.fov]
	# Look down at the actual paste table. The loose eighth sits over the stack.
	g.hold_view(g.eve.HERE+Vector3(-.524,.083,.42),g.eve.HERE+Vector3(-.506,.796,.08),53.)
	g.ui.game=self
	g.ui.dot=false
	g.ui.action=""
	g.ui.hint_time=.0
	g.eve.pieces.FoldBlank.hide()
	g.snd.fx("paper",-16.,.871)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	refresh()

func refresh():
	profile=Paper.edge(code)
	unchanged=code==Paper.ZERO
	knots.clear()
	for i in 9:knots.append(FOLD+SIZE*Paper.site(i))

func cancel_press():
	pressed=false
	last=-1
	drag_value=-1

func step(g,dt):
	time+=dt
	left=maxf(.0,left-dt)
	turning=move_toward(turning,1. if unfolded else 0.,dt*(1.356 if g.bob else 17.))
	for j in range(scraps.size()-1,-1,-1):
		var bit=scraps[j]
		bit[1]+=Vector2.DOWN*dt*351.
		bit[0]+=bit[1]*dt
		bit[2]+=dt*bit[3]
		bit[4]-=dt
		if bit[4]<0.:scraps.remove_at(j)

func position_of(i):
	return knots[i]

func snip(g,which,want=-1):
	if which<0 or which>=code.size():return
	chosen=which
	var n=(code[which]+1)%4 if want<0 else want
	if n==code[which]:return
	old.append(code.duplicate())
	if old.size()>64:old.pop_front()
	code[which]=n
	if n!=0 and g.bob:
		for i in 3:
			var start=position_of(which)
			scraps.append([start,Vector2(sin(which+i*7.47)*141.,-94.-i*32.),.29,7.-i,.916])
	refresh()
	hint=""
	left=.0
	g.snd.fx("paper",-20.,1.467+float(n)*.117)
	g.snd.fx("snip",-18.,.943+float(which)*.034)

func target(p):
	var choice=-1
	var maximum=51.
	for j in 9:
		var dist=p.distance_to(position_of(j))
		if dist<maximum:
			choice=j
			maximum=dist
	return choice

func fold(g,value):
	cancel_press()
	if value==unfolded:return
	unfolded=value
	g.snd.fx("paper",-17.,1.137 if value else .982)

func lay(g):
	if unchanged:
		example=1
		old.append(code.duplicate())
		code=Paper.GRANDMA.duplicate()
		refresh()
		fold(g,true)
		hint="奶奶比了朵花。"
		left=3.
		return
	if not unfolded:
		fold(g,true)
		return
	leave(g,true)

func input(g,e,k,click):
	if k==KEY_X:
		leave(g,false)
		return
	var mouse=e is InputEventMouse
	var p=Vector2(-1881,-1881) if not mouse else e.position-g.ui.size*.5
	var right=e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT and e.pressed
	var wheel=e.button_index if e is InputEventMouseButton and e.pressed else 0
	if e is InputEventMouseButton and not e.pressed and e.button_index==MOUSE_BUTTON_LEFT:cancel_press()
	if k in [KEY_E,KEY_ENTER] or click and PASTE.has_point(p):
		lay(g)
		return
	if k==KEY_SPACE or click and (OPEN.has_point(p) or unfolded and AREA.has_point(p)) or unfolded and right:
		fold(g,not unfolded)
		return
	if k==KEY_F or click and DEMO.has_point(p):
		cancel_press()
		old.append(code.duplicate())
		code=(Paper.GRANDMA if example%2==0 else Paper.LEAF).duplicate()
		example+=1
		hint="奶奶给我打了个样。" if example%2==1 else "这一朵留的边更宽。"
		left=2.46
		refresh()
		fold(g,true)
		g.snd.fx("paper",-16.,.748)
		return
	if k in [KEY_BACKSPACE,KEY_Z] or click and UNDO.has_point(p):
		cancel_press()
		if not old.is_empty():
			code=old.pop_back()
			refresh()
			g.snd.fx("paper",-17.,.768)
			hint=""
		return
	if k in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT]:
		fold(g,false)
		chosen=posmod(chosen+(-1 if k in [KEY_A,KEY_LEFT] else 1),9)
		g.snd.fx("slide",-29.,1.385)
		return
	if k in [KEY_W,KEY_UP,KEY_S,KEY_DOWN,KEY_DELETE] or wheel in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		fold(g,false)
		var delta=1 if k in [KEY_W,KEY_UP] or wheel==MOUSE_BUTTON_WHEEL_UP else -1
		snip(g,chosen,0 if k==KEY_DELETE else posmod(code[chosen]+delta,4))
		return
	if unfolded or not mouse:return
	var i=target(p)
	if i<0:return
	if right:
		snip(g,i,0)
		return
	if click:
		pressed=true
		last=i
		snip(g,i)
		drag_value=code[chosen]
	elif e is InputEventMouseMotion:
		if pressed and i!=last:
			last=i
			snip(g,i,drag_value)
		elif not pressed:chosen=i

func leave(g,put_up):
	cancel_press()
	g.ui.game=null
	g.ui.dot=true
	g.focusing=false
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.player.position=previous[0]
	g.player.rotation.y=previous[1]
	g.eye.rotation.x=previous[2]
	g.eye.fov=previous[3]
	if put_up:
		g.read.eve_paper=code.duplicate()
		g.read.eve_petals=9-code.count(0)
		g.eve.mount(g,code)
		g.pending="nightline"
		g.play_lines("eve_hung")
	else:
		g.read.erase("snowcut")
		g.eve.pieces.FoldBlank.show()
		g.pending="snowcut"
		g.play_lines("eve_rest")

func piece(u,verts,tone,scrape):
	u.draw_colored_polygon(verts,tone)
	var border=verts.duplicate()
	border.append(verts[0])
	u.draw_polyline(border,scrape,1.13,true)

func draw_sheet(u):
	var smooth=smoothstep(.0,1.,turning)
	var width=lerpf(SIZE,RADIUS,smooth)
	var at=FOLD.lerp(MID,smooth)
	if smooth<.995:
		# The thickness of the folded sheet is drawn with the same cut lines.
		for j in range(4,0,-1):
			var under=PackedVector2Array()
			for point in profile:under.append(at+point*width+Vector2(-2.17*j,1.971*j)*(1.-smooth))
			piece(u,under,Color("73251d"),Color("b7412e"))
	if smooth>.003:
		# Unfold in reverse crease order. An edge-on eighth has zero area,
		# so skip it instead of sending a degenerate path to the renderer.
		var first=cos(PI*smoothstep(.0,.397,turning))
		var twice=cos(PI*smoothstep(.299,.728,turning))
		var last_fold=cos(PI*smoothstep(.609,1.,turning))
		for i in range(7,0,-1):
			if (i&1 and first>.999) or (i&2 and twice>.999) or (i&4 and last_fold>.999):continue
			var crossing=(first if i&1 else 1.)*(twice if i&2 else 1.)*(last_fold if i&4 else 1.)
			if absf(crossing)<.041:continue
			var out=PackedVector2Array()
			for v in profile:
				var q=v
				if i&1:q=v.lerp(Vector2(v.y,v.x),.5-.5*first)
				if i&2:q.x*=twice
				if i&4:q.y*=last_fold
				out.append(at+q*width)
			var base=Color("af3022").lightened(.027*(i%2))
			piece(u,out,base.darkened(.27*(1.-absf(crossing))),Color("db654153"))
	var upper=PackedVector2Array()
	for v in profile:upper.append(at+v*width)
	piece(u,upper,Color("b43725"),Color("e76c43c4"))
	if not unfolded and turning<.063:
		# Paper fibres run across the face and stop at the scissor line.
		for i in 43:
			var x=sin(i*72.327)*.22+.65
			var v=Vector2(x,x*(.494+.27*cos(i*4.315)))
			if not Geometry2D.is_point_in_polygon(v,profile):continue
			var xy=at+v*width
			u.draw_line(xy,xy+Vector2(7.1,1.617),Color("ffd48b19"),.96,true)
		for i in 9:
			var chosen_now=i==chosen
			var tip=position_of(i)
			var far=Paper.TIPS[(i/3+2)%3]
			var n=(Paper.site(i)-far).normalized()
			var p=tip+n*15.
			if chosen_now:
				for j in 2:
					var angle=-.226+j*.452
					u.reply.pencil(u,p+n.rotated(angle)*39.,p-n*13.,Peach,1.77)
					u.draw_arc(p+n.rotated(angle)*43.,7.,.06,TAU,16,Peach,1.74,true)
				u.draw_circle(p,3.,Linen,true,-1.,true)
			u.draw_circle(tip,5.31,Ink,true,-1,true)
			u.draw_circle(tip,3.996,Peach if chosen_now else Linen,code[i]!=0,-1. if code[i] else 1.49,true)
	for s in scraps:
		var tr=Transform2D(s[2],s[0])
		var fragment=PackedVector2Array([tr*Vector2(4,8),tr*Vector2(-5,6),tr*Vector2(2,-6)])
		u.draw_colored_polygon(fragment,Color("db5934",clampf(s[4]*3.,0.,1.)))

func draw(u):
	var d=u.press
	var center=u.size*.5
	var cursor=u.get_local_mouse_position()-center
	u.draw_texture_rect(d.shadow,Rect2(Vector2.ZERO,u.size),false)
	u.draw_rect(Rect2(Vector2.ZERO,u.size),Color("100f168d"))
	u.draw_set_transform(center)
	draw_sheet(u)
	d.print_ink(u,"腊 月 廿 九",Vector2(-633,-288),25,Peach,d.hand,0,2)
	d.print_ink(u,"剪 窗 花",Vector2(-637,-206),54,Linen,d.hand,0,2)
	d.print_ink(u,"奶奶说",Vector2(-632,-97),25,Peach,d.hand,0,2)
	var words=["折三折，一边留点儿。","别剪到手。"] if not unfolded else ["拿远点儿看。","这儿得过太阳。"]
	if unchanged:words=["左键剪，右键补。","顺着白点划也行。"]
	if left>0. and hint!="":words=[hint,""]
	for i in 2:d.print_ink(u,words[i],Vector2(-631,-40+i*44),25,Linen,d.hand,0,2,317)
	d.print_ink(u,"F    看奶奶怎么剪",Vector2(-632,245),25,Peach if DEMO.has_point(cursor) else Linen,d.hand,0,1)
	d.print_ink(u,"Z    退一剪",Vector2(-632,339),25,Peach if UNDO.has_point(cursor) else (Shale if old.is_empty() else Linen),d.hand,0,1)
	if not unfolded:
		d.print_ink(u,"透光看",Vector2(473,-249),24,Linen,d.hand,1,2)
		Paper.draw_ink(u,code,Vector2(473,-115),95.,Color("d8744c"),-.053)
		var name=Paper.NAMES[code[chosen]]
		d.print_ink(u,"第 "+str(chosen+1)+" 处    "+name,Vector2(473,32),26,Peach,d.hand,1,2)
	else:d.print_ink(u,"再添一剪也来得及。",Vector2(479,-61),25,Linen,d.hand,1,2)
	d.print_ink(u,"空格    "+("再折起来" if unfolded else "展开看看"),Vector2(610,244),27,Peach if OPEN.has_point(cursor) else Linen,d.hand,2,2)
	var text="借奶奶的样子" if unchanged else ("贴到玻璃上" if unfolded else "看看全样")
	d.print_ink(u,"E    "+text,Vector2(610,337),31,Peach if PASTE.has_point(cursor) or unfolded else Linen,d.hand,2,2)
	d.print_ink(u,"← →   挪剪子      ↑ ↓   换刀口       X   先放下",Vector2(-35,337),23,Linen,d.hand,1,2,604)
	u.draw_set_transform(Vector2.ZERO)
