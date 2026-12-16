extends "res://scripts/play/at_table.gd"
const Road=preload("res://scripts/play/rail_lines.gd")
const Book=preload("res://scripts/world/ticket_book.gd")
const SPEED=10.76
var rules=Road.new()
var deck=Book.new()
var stage="still"
var cursor=0
var dragging=false
var seconds=.0
var playing=false
var rumple=.0
var touched=false

func table(g):
	var here=g.phase in ["lastdesk","lastglass"]
	if not here:
		if deck.root:deck.root.hide()
		return
	deck.build(g)
	root=deck.root
	root.show()
	stage="still"
	if g.read.has("rail_story"):rules.set_story(g.read.rail_story)
	else:rules.clear()
	deck.reset()
	deck.show_leaf(g,g.read,stage,0)

func angle(g):
	var next=view.get_viewport().get_visible_rect().size
	if extent==next:return
	extent=next
	cancel_press()
	var fov=maxf(34.62,rad_to_deg(2.*atan(.515/maxf(.61,next.aspect()))))
	g.hold_view(Book.P+Vector3(.008,-1.256,-.126),Book.P+Vector3(.008,.017,-.012),fov)

func begin(g):
	view_table(g)
	angle(g)
	rules.clear()
	rumple=.0
	touched=false
	mark(g,"line")
	g.ui.hint_time=.0
	g.ui.hint=""

func mark(g,id):
	stage=id
	cursor=Road.A-1 if id=="line" else 0
	dragging=false
	seconds=.0
	time_left=.0
	playing=id=="run"
	deck.reset()
	refresh(g)
	g.snd.fx("paper",-13.,1.236 if playing else .85)

func refresh(g):deck.show_leaf(g,g.read,stage,cursor)

func cancel_press():
	if dragging and stage=="line":
		rules.undo()
		deck.picture.queue_redraw()
		deck.viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	if deck.root:
		deck.reset()
		deck.light.visible=stage!="still"
	dragging=false
	if stage=="run" and playing:playing=false

func relative(p):
	var q=desk(p,Book.TOP)
	return Vector2(q.x,q.z)/Book.SIZE+Vector2(.5,.5)

func edge(p):
	return Rect2(-.04,-.04,1.08,1.08).has_point(p)

func pencil(g,p):
	rules.trace(p)
	deck.move_nib(rules.pos(Road.A+rules.from)/Road.SIZE)
	refresh(g)

func roll(g,f):
	var page=clampi(f,0,Road.LAST)
	if page==cursor:return
	cursor=page
	if cursor==Road.LAST:
		playing=false
		touched=true
	if cursor%4==0 or not playing:
		g.snd.fx("paper",-25. if playing else -19.,1.19+.11*sin(float(cursor)))
	rumple=.11
	refresh(g)

func edit(g):
	if stage=="run":
		mark(g,"mark")
		return
	if stage=="mark":
		mark(g,"line")
		return
	if rules.undo():
		g.snd.fx("pencil",-19.,1.43)
		refresh(g)

func next_stage(g):
	if stage=="line":
		if not rules.drawn:rules.shape(0)
		mark(g,"mark")
	elif stage=="mark":
		touched=false
		mark(g,"run")
	elif playing:
		roll(g,Road.LAST)
	elif touched:
		g.read.rail_story=rules.record()
		# If this was drawn after examining the ticket, the start of the
		# classroom remains the bookmark. Update its margin, not its pose.
		if g.phase=="lastglass":g.saves.remember_walk(g)
		var lines=g.folio.after(g)
		table(g)
		back(g,lines)
	else:
		playing=true
		seconds=.0

func play(g):
	if cursor==Road.LAST:
		roll(g,0)
		playing=true
	else:playing=not playing
	seconds=.0

func handle(g,ev,click):
	var q=relative(ev.position)
	var p=q*Road.SIZE
	if ev is InputEventMouseButton and ev.pressed:
		if ev.button_index==MOUSE_BUTTON_RIGHT:
			if dragging:cancel_press()
			else:edit(g)
			return
		if ev.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			if not dragging:adjust(g,-1 if ev.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
			return
	if click and which_label(ev.position)==11:
		next_stage(g)
		return
	if click and edge(q):
		if stage=="line":
			rules.begin(p)
			g.snd.fx("pencil",-13.,1.034)
		if stage=="run":playing=false
		dragging=true
	if not dragging:return
	if stage=="line":pencil(g,p)
	elif stage=="mark":
		rules.wait_at(p)
		refresh(g)
	else:roll(g,Road.locate(p.x))
	if ev is InputEventMouseButton and not ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT:
		dragging=false
		deck.reset()
		refresh(g)

func adjust(g,n):
	match stage:
		"line":
			rules.raise_line(n*42.)
			g.snd.fx("pencil",-15.,1.071)
		"mark":
			rules.meet=clampi(rules.meet+n,1,Road.LAST-1)
			g.snd.fx("pencil",-19.,1.471)
		"run":
			playing=false
			roll(g,cursor+n)
			return
	refresh(g)

func input(g,ev,key,click):
	if key==KEY_X:
		g.read.erase("thumbbook")
		table(g)
		back(g,["周远|我把票摞整齐。轻轻一磕，掉下来好些橡皮渣。"])
		return
	if ev is InputEventMouse:
		handle(g,ev,click)
		return
	if not key:return
	if dragging:
		cancel_press()
		return
	if key in [KEY_Z,KEY_BACKSPACE]:
		edit(g)
		return
	if key in [KEY_E,KEY_ENTER,KEY_KP_ENTER]:
		next_stage(g)
		return
	if key==KEY_SPACE:
		if stage=="run":play(g)
		else:next_stage(g)
		return
	if key in [KEY_LEFT,KEY_A,KEY_UP,KEY_W]:adjust(g,-1)
	if key in [KEY_RIGHT,KEY_D,KEY_DOWN,KEY_S]:adjust(g,1)
	if key in [KEY_1,KEY_2,KEY_3,KEY_F]:
		var i=key-KEY_1
		if key==KEY_F:i=posmod((rules.region() if stage=="line" else rules.stop())+1,3)
		match stage:
			"line":rules.shape(Road.SKEL[i])
			"mark":rules.meet=Road.STOPS[i]
			"run":
				play(g)
				return
		g.snd.fx("pencil",-16.,.92+.172*i)
		refresh(g)

func step(g,dt):
	angle(g)
	if stage=="run" and playing:
		seconds+=dt*SPEED
		if seconds>=1.:
			var move=floori(seconds)
			seconds-=move
			roll(g,cursor+move)
	rumple=maxf(.0,rumple-dt)
	var turn=sin(PI*rumple/.11) if stage=="run" else .0
	deck.turn(turn*(.415 if g.ui.dim_flash else 1.))

func draw(u):
	var first="小满的字    两个红点之间，给我接一截栏杆。"
	var keys="按住左键在纸上画    ↑ ↓ 改高度    1 2 3 试画    Z 擦掉    X 放下"
	var ok="接好了"
	if stage=="mark":
		first="周远    我拿笔尖点了一个地方。我就在这儿等。"
		keys="点纸上任一处    ← → 挪一挪    1 2 3 换地方    Z 再画    X 放下"
		ok="翻给她看"
	elif stage=="run":
		first="周远    我放松拇指，听它一张一张落下去。"
		keys="空格 翻动或停住    左右键、滚轮或拖动画面    Z 退回去改    X 放下"
		if cursor==Road.LAST:first="小满的字    最后一张，留给你了。"
		ok="翻到底" if playing else ("留下这本" if touched else "接着翻")
	foot(u,first,keys)
	var px=clampi(int(u.size.y*.034),18,28)
	var at=Vector2(u.size.x*.854,u.size.y-clampf(u.size.y*.16,79.,128.)*.65)
	var width=u.press.print_ink(u,ok+"   E",at,px,Gold,u.press.hand,1,2,u.size.x*.22)
	var p=at+Vector2(-width*.5,6.)
	u.reply.pencil(u,p,p+Vector2(width,1.4),Gold,1.62)
	labels[11]=Rect2(at-Vector2(width*.5,px),Vector2(width,px*1.4)).grow(9.)
