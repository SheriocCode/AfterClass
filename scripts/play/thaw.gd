extends RefCounted
# The enamel pan and all eight sheets of ice are part of the room. A mouse
# stroke, a tap, or a nudge on the keyboard fractures the same physical seam.
const Site=preload("res://scripts/world/half_storey.gd")
const PAN=Site.PAN
const HERE=PAN+Vector3(.0,.171,.035)
const CAMERA=Vector3(3.963,7.362,-1.124)
const LOOK=PAN+Vector3.UP*.106
const LABEL=["带一片叶的","最黑的","磕了个窝的"]
var site
var eye
var choice=1
var held=-1
var seam=1
var chips=[]
var when=[]
var timer=.0
var close=.0
var help=false
var rubbing=false
var pause=.0
var cool=.0
var cracked=.0
var done=.0



static func valid(r):
	for name in ["loft_keel","loft_ate"]:
		if r.has(name) and (not r[name] is int or r[name] not in [0,1,2]):return false
	var pieces=r.get("loft_chips",[])
	if not pieces is Array or pieces.size()>=8:return false
	var old=[]
	for i in pieces:
		if not i is int or i<0 or i>7 or i in old:return false
		old.append(i)
	if not old.is_empty() and not r.has("loft_keel"):return false
	if r.has("loft_ate") and (r.has("loft_keel") or not pieces.is_empty()):return false
	return true

func begin(g):
	site=g.loft.land
	eye=g.eye
	g.loft.focus(g,CAMERA,LOOK,48.)
	g.ui.game=self
	timer=.0
	close=.0
	pause=.0
	cool=.0
	cracked=.0
	done=.0
	choice=1
	held=-1
	seam=1
	help=false

	rubbing=false
	chips=g.read.get("loft_chips",[]).duplicate()
	when=[]
	when.resize(8)
	when.fill(-3.)
	site.reset_pears()
	if g.read.has("loft_keel"):
		choice=g.read.loft_keel
		lift(g)
		close=1.
		pause=.0
	place()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func cancel_press():
	rubbing=false
	help=false

func finish(g,ate):
	var plate=held
	site.reset_pears(plate if ate else -1)
	if ate:
		g.read.erase("loft_chips")
		g.read.erase("loft_keel")
		g.read["loft_ate"]=plate
		g.read["loft_pear"]=true
	else:
		g.read.erase("loft_pear")
		if plate>=0:
			g.read["loft_keel"]=plate
			g.read["loft_chips"]=chips.duplicate()
	g.loft.back(g)
	g.ui.game=null
	site=null
	eye=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if ate:g.play_lines("loft_bite")
	else:
		g.timeline=[]
		g.advance()

func next_seam(from,dir):
	for j in range(1,9):
		var i=posmod(from+dir*j,8)
		if i not in chips:return i
	return from

func lift(g):
	held=choice
	pause=.36
	seam=next_seam(0,1)
	g.snd.fx("paddle",-16.,1.295)

func break_at(g,i):
	if held<0 or done>.0 or i in chips or i<0 or pause>.0:return
	chips.append(i)
	when[i]=timer
	cool=.047
	cracked=.194
	g.snd.fx(Site.Tune.FRACTURE,-13.7+.266*chips.size(),.84+.051*i)
	if chips.size()==8:done=.72
	else:
		seam=next_seam(i,1)
		pause=.0

func pear_pos(j):
	return eye.unproject_position(site.parts["Pear"+str(j)].global_position)

static func ray(i):
	var a=TAU*(i+.5)/8.
	return Vector3(cos(a),.0,sin(a))

func where(i):
	return eye.unproject_position(site.ice[i].global_position+ray(i)*.054+Vector3.UP*.005)

func nearest(pos):
	var best=-1
	var d=eye.get_viewport().get_visible_rect().size.y*(.142 if held<0 else .114)
	for j in (3 if held<0 else 8):
		if held>=0 and j in chips:continue
		var p=pear_pos(j) if held<0 else where(j)
		if p.distance_to(pos)<d:
			d=p.distance_to(pos)
			best=j
	return best

func touch(g,pos,press):


	var i=nearest(pos)
	if i<0:return
	if held<0:
		choice=i
		if press:lift(g)
	else:
		seam=i
		if press and cool<=.0:break_at(g,i)

func input(g,e,k,click):
	if k in [KEY_X,KEY_BACKSPACE] or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_RIGHT and e.pressed):
		finish(g,chips.size()==8)
		return
	if done>.0:return
	if e is InputEventMouseButton and not e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		rubbing=false
	elif e is InputEventMouseMotion:
		touch(g,e.position,rubbing)
	elif click:
		rubbing=held>=0
		help=false
		cool=.0
		touch(g,e.position,true)
	elif k in [KEY_1,KEY_2,KEY_3] and held<0:
		choice=k-KEY_1

		lift(g)
	elif k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:
		var inc=1 if k in [KEY_RIGHT,KEY_D] else -1
		help=false

		if held<0:choice=posmod(choice+inc,3)
		else:seam=next_seam(seam,inc)
	elif k==KEY_F:
		if held<0:lift(g)
		help=true

	elif k in [KEY_E,KEY_ENTER,KEY_SPACE]:

		if held<0:lift(g)
		else:break_at(g,seam)

func place():
	var t=smoothstep(.0,1.,close)
	eye.fov=48.-11.85*t
	var push=.0023*sin(cracked*58.)*cracked/.194
	for j in 3:
		var node=site.parts["Pear"+str(j)]
		var p=PAN+Vector3((j-1)*.109,.107,.048 if j==1 else -.044)
		var twirl=Vector3(.116+sin(j*1.27)*.211,.462+j*.614,.611-j*.597)
		var left=(j==0 or (j==1 and held==0))
		var head=PAN+Vector3(-.129 if left else .129,.101,-.054)
		if held==j:
			head=HERE+Vector3(push,.007*sin(t*PI)+push*.5,.0)
			twirl=twirl.lerp(Vector3(.0,.092,.0),t)
		node.position=p.lerp(head,t)+Vector3.UP*(.00167*sin(timer*2.13+j)*(1.-t if held==j else 1.))
		node.rotation=twirl
	if held<0:return
	for i in 8:
		var bit=site.ice[i]
		var drop=clampf((timer-when[i])/.386,.0,1.) if i in chips else .0
		bit.visible=t>.282 and drop<1.
		var d=ray(i)
		var thin=.00137*(1.+sin(5.28*timer)) if seam==i and done==.0 else .0
		bit.position=site.parts["Pear"+str(held)].position+d*(thin+.0414*drop)+Vector3.UP*drop*(.047-.173*drop)
		bit.rotation=drop*Vector3(d.z*1.119,.127,-d.x*1.119)

func step(g,dt):
	timer+=dt
	pause=maxf(.0,pause-dt)
	cool=maxf(.0,cool-dt)
	cracked=maxf(.0,cracked-dt)
	if held>=0:close=move_toward(close,1.,dt*2.513)
	if done>.0:
		done=maxf(.0,done-dt)
		if done<=.0:
			finish(g,true)
			return
	elif help and pause<=.0:
		break_at(g,seam)
		pause=.27
	place()

func draw(u):
	var h=u.size.y
	var w=u.size.x
	var pearl=Color("ffefcc")
	var label="窗台上有三只，捞哪一只？"
	var keys="1   2   3   或用鼠标捞一个         X   先搁着"
	if done>.0:label="小满。拿个碗来。"
	elif held<0:
		for j in 3:
			var point=pear_pos(j)
			var at=point+Vector2(.0,h*.169)
			var color=pearl if j==choice else Color("d3dedf")
			if j==choice:
				u.draw_arc(point,h*.133,-.17,1.75,22,Color("faecbfad"),1.19,true)
				u.draw_arc(point,h*.139,2.096,4.177,24,Color("faecbf7d"),1.19,true)
			u.press.print_ink(u,str(j+1)+"   "+LABEL[j],at,22 if u.large else 20,color,u.press.hand,1,3,w*.234)
	elif close>=.84:
		label="顺着裂纹，把冰壳磕下来。"
		keys="点按、划过或按空格         F   两个人剥         X   放回去"
		if help:label="你那边，我这边。"
		var p=where(seam)
		var d=(p-pear_pos(held)).normalized()
		var a=d.orthogonal()
		var pt=p+d*h*(.043+.004*sin(4.128*timer))
		u.draw_polyline(PackedVector2Array([pt+a*6.+d*6.,pt,pt-a*6.+d*6.]),Color("fff2cbbf"),2.,true)
		u.draw_line(pt+d*5.,pt+d*18.,Color("fff2cbac"),1.5,true)
	if done>.0 or (held>=0 and close<.84):return
	u.draw_texture_rect(u.grad,Rect2(.0,h-156.,w,158.),false,Color(1.,1.,1.,.89))
	u.press.print_ink(u,label,Vector2(w*.5,h-78.),25 if u.large else 23,pearl,u.press.hand,1,3,w*.9)
	u.press.print_ink(u,keys,Vector2(w*.5,h-34.),21 if u.large else 18,Color("dfebdd"),u.press.hand,1,3,w*.94)
