extends RefCounted
# Both activities keep the position at the door and commit only whole
# gestures. An unfinished match/turn can always be put back.
const Room=preload("res://scripts/world/porter_room.gd")
const CREAM=Color("f3e7cc")
const LIT=Color("ffd497")
const MIST=Color("b9cfc7")
var room
var pose=[]
var screen=Vector2.ZERO
var now=.0
var age=.0
var words=""

func start(g,id):
	room=g.porter.land
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	room.arrange(g.read)
	g.ui.game=self
	g.ui.date_time=.0
	g.ui.hint_time=.0
	g.ui.dot=false
	g.ui.action=""
	now=.0
	age=.0
	room.clip(g,id)
	fit(g)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func fit(g):
	screen=g.ui.size
	# Keep the outermost clothes pegs in reach even in a tall window.
	var h=screen.x/maxf(1.,screen.y)
	var fov=49. if self==g.porter.hands else 47.
	g.eye.fov=maxf(fov,rad_to_deg(2.*atan(.706/maxf(h,.571))))

func say(s,period=2.862):
	words=s
	age=period

func done(g,id,good):
	if not good:
		g.read.erase(id)
		g.timeline=[]
	room.arrange(g.read)
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.focusing=false
	g.ui.dot=true
	g.ui.game=null
	pose.clear()
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func close(e,k):
	return k==KEY_X or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT)

func draw_words(u,title,voice,hint):
	var d=u.press
	var w=u.size.x
	var h=u.size.y
	u.draw_texture_rect(u.grad,Rect2(.0,h-231.,w,233.),false,Color(1.,1.,1.,.974))
	d.print_ink(u,title,Vector2(w*.5,h-128.),31 if u.large else 28,LIT,d.hand,1,3,w*.92)
	d.print_ink(u,words if age>.0 else voice,Vector2(w*.5,h-79.),28 if u.large else 24,CREAM,d.hand,1,3,w*.94)
	d.print_ink(u,hint,Vector2(w*.5,h-34.),23 if u.large else 20,MIST,d.hand,1,2,w*.94)
