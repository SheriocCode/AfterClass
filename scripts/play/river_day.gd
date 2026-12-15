extends RefCounted
var fish=preload("res://scripts/play/shoal.gd").new()
var beans=preload("res://scripts/play/shells.gd").new()
var hose=preload("res://scripts/play/sunshower.gd").new()
var mode=""
var part
var undo=[]
var down=false
var keys={}
var speaker=""
var words=""
var ttl=.0
var closing=false

func begin(g,id):
	if mode!="":return
	undo=[g.player.transform,g.eye.transform,g.eye.fov]
	part={"beans":beans,"fish":fish,"hose":hose,"lens":g.north.film,"edit":g.north.film,"wait":g.north.film,"replay":g.north.film}[id]
	mode=id
	closing=false
	cancel_press()
	g.focusing=true
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.caption=""
	g.girl.speaking=false
	g.player.velocity=Vector3.ZERO
	g.ui.dot=false
	g.ui.date_time=.0
	g.ui.game=self
	ttl=.0
	part.begin(g,self)

func line(g,who,s,length):
	g.ui.remember(who,s)
	speaker=who
	words=s
	ttl=length

func cancel_press():
	keys.clear()
	down=false

func axis():
	var x=float(keys.has(KEY_D) or keys.has(KEY_RIGHT))-float(keys.has(KEY_A) or keys.has(KEY_LEFT))
	var y=float(keys.has(KEY_S) or keys.has(KEY_DOWN))-float(keys.has(KEY_W) or keys.has(KEY_UP))
	return Vector2(x,y).limit_length(1.)

func input(g,ev,key,click):
	if closing:return
	if key==KEY_F:
		if mode in ["lens","edit"]:part.skip(g,self)
		else:finish(g)
		return
	if ev is InputEventKey and not ev.echo:
		if ev.pressed:keys[ev.keycode]=true
		else:keys.erase(ev.keycode)
		if ev.keycode==KEY_SPACE:down=ev.pressed
	if ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT:down=ev.pressed
	part.input(g,self,ev,key,click)

func step(g,dt):
	if closing:return
	if ttl>0.:ttl-=dt
	part.step(g,self,dt)

func finish(g):
	if closing or mode=="":return
	closing=true
	g.north.film.keep(g)
	g.player.velocity=Vector3.ZERO
	var response=part.leave(g)
	if mode!="lens":
		g.player.transform=undo[0]
		g.eye.transform=undo[1]
	g.eye.fov=undo[2]
	undo=[]
	mode=""
	part=null
	g.ui.dot=true
	g.ui.game=null
	g.focusing=false
	g.saves.remember_walk(g)
	g.timeline=response+g.timeline
	g.advance()

func draw(u):
	if mode=="":return
	if mode in ["lens","edit","wait","replay"]:
		part.draw(u)
		return
	var d=u.press
	var x=u.size.x*.5
	var h=u.size.y
	var h1=h-minf(h*.069,43.)
	var tools=part.words()
	if ttl>0.:
		u.draw_texture_rect(u.grad,Rect2(0,h-146.,u.size.x,147.),false)
		d.print_ink(u,speaker+"    "+words,Vector2(x,h1-42),24,d.CHALK,d.hand,1,4,x*1.713)
	else:
		u.draw_texture_rect(u.grad,Rect2(0,h-118.,u.size.x,119.),false)
	d.print_ink(u,tools,Vector2(x,h1),22,d.CHALK,d.hand,1,3,x*1.855)
