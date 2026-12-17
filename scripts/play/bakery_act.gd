extends RefCounted
# All three actions happen at the actual shop furniture. The view, pause
# cursor, object and dismissal are shared, the physical rules are separate.
const Site=preload("res://scripts/world/oven_shift.gd")
var site
var eye
var age=.0
var rest=.0
var assisting=false
var completing=.0

static func stop(e,k):
	return k in [KEY_X,KEY_BACKSPACE] or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT and e.pressed)

func cancel_press():
	assisting=false

func open(g,cam,look,fov):
	site=g.batch.land
	eye=g.eye
	g.batch.focus(g,cam,look,fov)
	g.ui.game=self
	age=.0
	rest=.0
	assisting=false
	completing=.0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func close(g,lines):
	g.batch.back(g)
	g.ui.game=null
	site=null
	eye=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if lines!="":g.play_lines(lines)
	else:
		g.timeline.clear()
		g.advance()

func arrow(u,p,d,c):
	var q=d.orthogonal()
	u.draw_polyline(PackedVector2Array([p+q*5.-d*6.,p,p-q*6.-d*7.]),c,2.,true)
	u.draw_line(p-d*1.5,p-d*19.,c,1.61,true)

func words(u,s,hint):
	var w=u.size.x
	var h=u.size.y
	u.draw_texture_rect(u.grad,Rect2(0.,h-171.,w,174.),false,Color(1.,1.,1.,.933))
	u.press.print_ink(u,s,Vector2(w*.5,h-78.),24 if u.large else 23,Color("ffefcb"),u.press.hand,1,3,w*.918)
	u.press.print_ink(u,hint,Vector2(w*.5,h-36.),21 if u.large else 18,Color("ebebdc"),u.press.hand,1,3,w*.943)
