extends RefCounted
const Way=preload("res://scripts/play/two_doors.gd")
const Lab=preload("res://scripts/world/terminal_room.gd")
const KEYS=[[KEY_UP,KEY_W],[KEY_RIGHT,KEY_D],[KEY_DOWN,KEY_S],[KEY_LEFT,KEY_A]]
var picture
var room
var page=0
var p=Vector2i.ZERO
var previous=[]
var moves=[]
var records=[]
var over=-1
var pointer=Vector2(-20.,-20.)
var clock=.0
var hand=false
var wait=.0
var mood=.0
var rest=[]
var lesson=false

func begin(g,r,shown=false):
	room=r
	rest=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible]
	lesson=shown
	g.player.velocity=Vector3.ZERO
	g.ui.dot=false
	g.girl.hide()
	g.ui.caption=""
	g.ui.game=self
	g.ui.action=""
	g.ui.band=""
	g.ui.date_time=.0
	g.ui.hint_time=.0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	picture=r.picture
	picture.reset("game")
	pointer=Vector2(-20.,-20.)
	over=-1
	clock=.0
	records=[]
	page=0
	restart()
	chair(g)
	g.snd.fx("chair",-18.,.813)

func chair(g):
	var mid=Lab.HERE+Lab.SPOT+Lab.GLASS
	g.hold_view(mid+Vector3(0.,-1.58,.551),mid-Vector3.UP*.016,35.9)

func restart():
	p=Way.start(page)
	previous=[]
	moves=[]
	mood=.0
	hand=false
	picture.compose(page,p,p,0)

func cancel_press():
	over=-1
	hand=false
	if picture:picture.hop=-1

func step(g,dt):
	clock+=dt
	if mood>.0:
		mood-=dt
		if mood<=.0:picture.notice=""
	if hand:
		wait-=dt
		if wait<=.0:
			wait=.321
			follow(g)

func draw_at_screen(g,pixel):
	# The surface is slightly barrel-distorted by the glass. Invert the
	# same mapping when projecting test targets, without magic window sizes.
	var q=pixel/Vector2(picture.PIXELS)-Vector2(.5,.5)
	var plane=q
	for k in 3:plane=q/(1.+.059*plane.length_squared())
	var center=room.partner.global_position
	return g.eye.unproject_position(center+Vector3(plane.x*.348,-plane.y*.259,.0))

func pixel_at(g,pos):
	var w=g.eye.project_ray_origin(pos)
	var d=g.eye.project_ray_normal(pos)
	if absf(d.z)<.01:return Vector2(-1000,-1000)
	var center=room.partner.global_position
	var point=w+d*((center.z-w.z)/d.z)-center
	var plane=Vector2(point.x/.348,-point.y/.259)
	return (plane*(1.+.059*plane.length_squared())+Vector2(.5,.5))*Vector2(picture.PIXELS)

func lane_hit(g,pos):
	var at=pixel_at(g,pos)
	for i in 2:
		if p[i]==Way.end_at(page,i) or absf(at.x-106.-171.*i)>84.:continue
		var offset=at-picture.cell(i,p[i])
		if absf(offset.x)>79. or absf(offset.y)>68. or offset.length()<6.:continue
		var d=(1 if offset.x>0 else 3) if absf(offset.x)>absf(offset.y) else (2 if offset.y>0 else 0)
		if Way.go(page,p,d)[i]!=p[i]:return d
	return -1

func walk(g,d):
	var q=Way.go(page,p,d)
	if q==p:
		g.snd.fx("cap_key",-21.,.67)
		picture.notice="到头了，换个方向。"
		mood=1.94
		return
	var before=Way.lit(page,p)
	var after=Way.lit(page,q)
	g.snd.fx("cap_key",-15.,.971+float((moves.size()*5)%13)*.011)
	if before!=after:
		if after==3:
			g.snd.fx("shared_bell",-16.,1.123 if page==1 else .943)
			hand=false
		else:g.snd.fx("first_window",-18.,1.138 if after==2 else .846)
	previous.append(p)
	moves.append(d)
	picture.compose(page,p,q,moves.size())
	p=q

func follow(g):
	var trail=Way.solve(page,p)
	if trail.is_empty():
		hand=false
		return
	walk(g,trail[0])
	if trail.size()>1:picture.hint=trail[1]

func hint(g):
	# One nudge first. A second tap offers the keyboard to Xiaoman. Moving
	# manually (including undo) takes it back immediately.
	if hand:
		hand=false
		return
	if Way.lit(page,p)==3:return
	if picture.hint>=0:
		hand=true
		wait=.014
		return
	var trail=Way.solve(page,p)
	if trail.size()>0:
		picture.notice=""
		picture.hint=trail[0]
		g.snd.fx("cap_key",-18.,1.254)

func go_back(g):
	if moves.is_empty():
		if page==1:
			page=0
			var old=records.pop_back()
			restart()
			for d in old:
				moves.append(d)
				previous.append(p)
				p=Way.go(page,p,d)
			if not previous.is_empty():picture.compose(page,previous[-1],p,moves.size())
		return
	moves.pop_back()
	var origin=p
	p=previous.pop_back()
	picture.compose(page,origin,p,moves.size())
	g.snd.fx("cap_key",-16.,.791)

func exit(g):
	if (page==0 and Way.lit(0,p)>0) or Way.lit(page,p)==3:
		records.append(Way.strip_of(page,moves))
	g.read.lab_keys=records.duplicate(true)
	g.ui.dot=true
	g.ui.game=null
	g.girl.visible=rest[3]
	g.focusing=false
	g.player.transform=rest[0]
	g.eye.transform=rest[1]
	g.eye.fov=rest[2]
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	picture.reset("cover")
	g.snd.fx("cap_key",-15.,.716)
	hand=false
	if lesson:
		room.switch(g,"form")
		g.timeline=["赵小满|我得把这个键盘借给下一组了。咱俩走到哪儿了，你可得记着。"]
	g.advance()

func controls():
	var l=Way.lit(page,p)
	var row=[[KEY_Z,"Z   退一步" if (page==0 or not moves.is_empty()) else "Z   上一页"],[KEY_R,"R   重走"]]
	if l!=3:row.append([KEY_F,"F   我来" if hand else ("F   跟她走" if picture.hint>=0 else "F   问路")])
	if l==3:row.append([KEY_E,"E   再玩上学" if page==0 else "E   放下键盘"])
	elif page==0 and l!=0:row.append([KEY_E,"E   先敲这家"])
	if page==0 or l!=3:row.append([KEY_X,"X   留下放学那页" if page==1 else ("X   放下键盘" if l else "X   换小满")])
	return row

func seat(u,i,n):
	var span=minf(float(n)*232.,u.size.x-56.)
	return Rect2(u.size.x*.5+span*(float(i)/n-.5),u.size.y-64.,span/n,57.)

func hit(u,pos):
	var row=controls()
	for i in row.size():
		if seat(u,i,row.size()).has_point(pos):return i
	return -1

func input(g,ev,k,click):
	if ev is InputEventMouse:
		pointer=ev.position
		over=hit(g.ui,pointer)
		picture.hop=lane_hit(g,pointer)
		if click and over>=0:k=controls()[over][0]
		elif click and picture.hop>=0:k=KEYS[picture.hop][0]
		elif ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_RIGHT:k=KEY_Z
	if k==0:return
	if k==KEY_F:
		hint(g)
		return
	hand=false
	var l=Way.lit(page,p)
	for d in 4:
		if k in KEYS[d] and l!=3:
			walk(g,d)
			return
	match k:
		KEY_Z,KEY_BACKSPACE:go_back(g)
		KEY_R:restart()
		KEY_X:exit(g)
		KEY_E,KEY_SPACE,KEY_ENTER:
			if l==3 and page==0:
				records.append(Way.strip_of(page,moves))
				page=1
				restart()
				g.snd.fx("cap_key",-15.,1.28)
			elif l==3 or (l and page==0):exit(g)
			else:
				picture.notice="沿着砖路走到门口。"
				mood=1.765

func draw(u):
	var mid=u.size.x*.5
	var y=u.size.y
	var l=Way.lit(page,p)
	var line="方向键一起走，或点脚边的砖路。送红辫去饭桌，蓝辫去表铺。"
	if page==1:line="送两个人去插着小旗的校门。可以等一等，也可以一起到。"
	if page==0 and l in [1,2]:line="另一扇窗还黑着。接着走，或者先敲开眼前这扇门。"
	if l==3:line="小满把下一页翻给我看。要试试第二天的早读吗？" if not page else "她的圆珠笔在本子上画了两个圈。"
	if hand:line="她用一根指头慢慢带着我走。随时可以接手。"
	u.draw_texture_rect(u.grad,Rect2(0,y-163.,u.size.x,163.),false)
	u.say(line,Vector2(mid,y-73.),29 if u.large else 25,u.white,1,true)
	var row=controls()
	for i in row.size():
		var foot=seat(u,i,row.size())
		var col=u.amber if foot.has_point(pointer) or row[i][0]==KEY_E else Color("cee4d4")
		u.say(row[i][1],Vector2(foot.get_center().x,y-28.),25 if u.large else 22,col,1,true)
