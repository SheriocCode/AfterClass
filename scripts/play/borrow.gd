extends RefCounted
const Art=preload("res://scripts/ui/borrow_art.gd")
const Album=preload("res://scripts/ui/album_print.gd")
var painter=Art.new()
var t=.0
var leaves=[]
var page=0
var reading=false
var opened=false
var external=false
var drag=false
var flick=.0
var pointer=Vector2(-100,-100)
var printing=false
var wait=.0
var note=""
var path=""

static func valid(r):
	if r.has("loft_page") and r.has("loft_draft"):return false
	for k in ["loft_page","loft_draft"]:
		if not r.has(k):continue
		var cells=r[k]
		if not cells is Array or cells.size()!=3:return false
		var empty=false
		for bit in cells:
			if not bit is int or bit not in [-1,0,1]:return false
			if bit<0:empty=true
			elif empty:return false
		if empty and k=="loft_page":return false
	if r.has("loft_index"):
		var i=r.loft_index
		if not r.has("loft_draft") or not i is int or i<0 or i>3:return false
		for j in i:
			if r.loft_draft[j]==-1:return false
	return true

func setup(g,r,other):
	opened=true
	reading=r.has("loft_page")
	external=other
	page=0 if reading else r.get("loft_index",0)
	leaves=r.get("loft_page",r.get("loft_draft",[-1,-1,-1])).duplicate()
	t=.0
	flick=.21
	wait=.0
	path=""
	drag=false
	pointer=Vector2(-100,-100)
	g.ui.journal.rustle()

func begin(g):
	g.loft.focus(g,Vector3(.199,5.814,-2.272),g.loft.Site.PAPER,49.)
	setup(g,g.read,false)
	g.ui.game=self
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func finish(g,save):
	opened=false
	drag=false
	g.ui.journal.rustle()
	if external:return
	if not reading:
		if save:
			g.read["loft_page"]=leaves.duplicate()
			g.read["loft_book"]=true
			g.read.erase("loft_draft")
			g.read.erase("loft_index")
		else:
			g.read["loft_draft"]=leaves.duplicate()
			g.read["loft_index"]=page
			g.read.erase("loft_book")
	g.loft.back(g)
	g.ui.game=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if not reading and save:g.play_lines("loft_done")
	else:
		g.timeline=[]
		g.advance()

func now():
	return leaves[page] if page<3 else -1

func hover():
	if page==3 or reading:return -1
	if pointer.y>=175 and pointer.y<454:
		if pointer.x>=783 and pointer.x<1051:return 0
		if pointer.x>=1051 and pointer.x<1316:return 1
	return -1

func mark(g,j):
	if page>2 or reading or j not in [0,1]:return
	if leaves[page]!=j:
		leaves[page]=j
		g.snd.fx("pencil",-15,.958+j*.161)
	drag=false

func turn(g,forward):
	if forward and page==3:
		finish(g,true)
		return
	if not forward and page==0:return
	if forward and now()==-1:
		flick=.5
		g.snd.fx("tick",-24.)
		return
	page+=1 if forward else -1
	pointer=Vector2(-100,-100)
	drag=false
	wait=.0
	flick=.79
	g.ui.journal.rustle()

func cancel_press():
	drag=false

func keep(g):
	if printing or DisplayServer.get_name()=="headless":return
	printing=true
	var out=g.get_viewport()
	g.ui.queue_redraw()
	await RenderingServer.frame_post_draw
	var img=out.get_texture().get_image()
	if img and not img.is_empty():
		var dim=Art.SIZE*minf(img.get_width()/Art.SIZE.x,img.get_height()/Art.SIZE.y)
		img=img.get_region(Rect2i(Vector2i((Vector2(img.get_size())-dim)*.5),Vector2i(dim)))
	path=Album.print_page(img,"借一天_"+Art.CHAPTER[page],g.testing or "--photos" in OS.get_cmdline_user_args())
	note="收进相册了" if path!="" else "没能保存，再试一次"
	wait=2.753
	printing=false
	g.snd.fx("note" if path!="" else "tick",-15.,.919,null,true)

func input(g,e,k,click):
	if printing:return
	if e is InputEventMouse:pointer=Art.fit(g.ui).affine_inverse()*e.position
	var press=e is InputEventMouseButton and e.pressed
	if k in [KEY_X,KEY_BACKSPACE,KEY_ESCAPE,KEY_B,KEY_J] or press and e.button_index==MOUSE_BUTTON_RIGHT or click and Art.STOW.has_point(pointer):
		finish(g,false)
		return
	if drag:
		if e is InputEventMouseButton and not e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			drag=false
			mark(g,hover())
		return
	if (reading or page==3) and (k==KEY_P or click and Art.PNG.has_point(pointer)):
		keep(g)
		return
	if k in [KEY_UP,KEY_W,KEY_PAGEUP] or reading and k in [KEY_LEFT,KEY_A] or press and e.button_index==MOUSE_BUTTON_WHEEL_UP or click and Art.PREV.has_point(pointer):
		turn(g,false)
		return
	if k in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_DOWN,KEY_S,KEY_PAGEDOWN] or reading and k in [KEY_RIGHT,KEY_D] or press and e.button_index==MOUSE_BUTTON_WHEEL_DOWN or click and Art.NEXT.has_point(pointer):
		turn(g,true)
		return
	if reading or page==3:
		if click:turn(g,pointer.x>718.)
		return
	if click:
		if pointer.distance_to(Art.PIN)<91. or (now()!=-1 and pointer.distance_to(Art.SPOTS[page][now()])<81.):
			drag=true
		else:mark(g,hover())
	elif k in [KEY_1,KEY_LEFT,KEY_A]:mark(g,0)
	elif k in [KEY_2,KEY_RIGHT,KEY_D]:mark(g,1)
	elif k==KEY_F:
		if now()==-1:mark(g,[0,1,0][page])
		turn(g,true)

func tick(dt):
	t+=dt
	flick=move_toward(flick,.0,dt*2.5)
	wait=maxf(.0,wait-dt)

func step(_g,dt):
	tick(dt)

func draw(u):
	painter.draw(u,self)
