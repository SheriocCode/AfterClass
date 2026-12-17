extends RefCounted
# A single movement with three possible shapes. No timing test. The sheet can
# be put back any number of times before it clears the basin.
const House=preload("res://scripts/world/bean_house.gd")
const PAN=House.BASIN
const CAMERA=PAN+Vector3(-.608,.611,.819)
const LOOK=PAN+Vector3(.0,.112,.032)
const SIDE=.238
const UP=.326
var site
var eye
var rod=-.18
var aim=.0
var height=.0
var tension=.0
var dip=.0
var time=.0
var folded=false
var started=false
var drag=false
var help=false
var keydown=false
var down=.0
var stamp=.0
var cool=.0

func begin(g):
	site=g.beans.land
	eye=g.eye
	g.beans.focus(g,House.P+CAMERA,House.P+LOOK,49.)
	g.ui.game=self
	rod=-.166
	aim=rod
	height=.0
	tension=.0
	dip=.0
	time=.0
	folded=false
	started=false
	cool=.0
	cancel_press()
	site.stick(rod,.0,.0,.0)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func cancel_press():
	drag=false
	help=false
	keydown=false

func finish(g,take):
	if take:
		g.read["bean_skin"]="fold" if folded else ("edge" if absf(rod)>.098 else "middle")
		g.read["bean_basin"]=true
	else:g.read.erase("bean_basin")
	site.reset_skin(g.read)
	g.beans.back(g)
	g.ui.game=null
	site=null
	eye=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if take:g.play_lines("bean_lift")
	else:
		g.timeline=[]
		g.advance()

func new_x(at):
	var p=eye.project_ray_origin(at)
	var dir=eye.project_ray_normal(at)
	if absf(dir.y)<.001:return rod
	return clampf(p.x+dir.x*(PAN.y-p.y)/dir.y-(House.P.x+PAN.x),-SIDE,SIDE)

func input(g,e,k,click):
	if k in [KEY_X,KEY_BACKSPACE] or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT and e.pressed):
		finish(g,cool>.0)
		return
	if cool>.0:return
	if e is InputEventMouseButton and not e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		drag=false
	elif e is InputEventMouseMotion:
		if drag:dip=clampf(stamp+(down-e.position.y)*1.36/g.ui.size.y,.0,UP)
		elif height<.014 and not help and not keydown:aim=new_x(e.position)
	elif click:
		down=e.position.y
		stamp=height
		dip=height
		if height<.014:
			aim=new_x(e.position)
			rod=aim
		drag=true
		help=false
	elif k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D] and height<.014:
		aim=clampf(aim+(.052 if k in [KEY_RIGHT,KEY_D] else -.052),-SIDE,SIDE)
		help=false
	elif k==KEY_F:
		drag=false
		aim=.0
		help=true
	elif e is InputEventKey and e.keycode in [KEY_SPACE,KEY_UP,KEY_W,KEY_ENTER,KEY_E]:
		keydown=e.pressed

func step(g,dt):
	time+=dt
	if cool>.0:
		cool+=dt
		site.stick(rod,UP+.007*sin(4.1*time),1.,time)
		if cool>.942:finish(g,true)
		return
	var held=drag or keydown or help
	if height<.014:rod=move_toward(rod,aim,dt*.661)
	tension=move_toward(tension,1. if held else .0,dt*4.96)
	var target=.0
	if (keydown or help) and tension>.92:target=UP
	elif drag and tension>.75:target=dip
	var was=height
	height=move_toward(height,target,dt*(.238 if target>height else .401))
	if height>.083 and not started:
		started=true
		g.snd.fx("paddle",-21.,1.527)
	if height<.015 and was>=.015 and started:
		folded=true
		started=false
		g.snd.fx("paddle",-18.,1.189)
	if height>=UP:
		cool=.001
		g.snd.fx("tin",-23.,1.33)
	site.stick(rod,height,maxf(tension,smoothstep(.0,.015,height)),time)

func draw(u):
	var h=u.size.y
	var w=u.size.x
	var title="筷子搁哪儿，就从哪儿往上挑。"
	var keys="左右挪筷子，按住空格或用鼠标往上提       F   帮我挑       X   搁下"
	if height>.282:title="别动，让那滴水先落下去。"
	elif height>.052:title="再抬高点儿。"
	elif folded:title="没事儿，捞起来还是一整张。"
	if cool>.0:return
	if height<.046 and not help:
		var p=eye.unproject_position(House.P+PAN+Vector3(rod,.037,.186))
		var dx=h*.013
		var c=Color("453327cb")
		for sign_x in [-1,1]:
			var tip=p+Vector2((2.36+.136*sin(time*3.115))*dx*sign_x,0)
			u.draw_polyline(PackedVector2Array([tip-Vector2(dx*sign_x,-dx),tip,tip-Vector2(dx*sign_x,dx)]),c,1.68,true)
	u.draw_texture_rect(u.grad,Rect2(.0,h-162.,w,164.),false,Color(1.,1.,1.,.87))
	u.press.print_ink(u,title,Vector2(w*.5,h-79.),28 if u.large else 25,Color("ffedc9"),u.press.hand,1,3,w*.9)
	u.press.print_ink(u,keys,Vector2(w*.5,h-34.),24 if u.large else 21,Color("dae8dc"),u.press.hand,1,3,w*.92)
