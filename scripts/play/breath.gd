extends RefCounted
# Two independent memories frame the player's own drawing. Nothing in
# the side panes writes to mist.marks. The card can revisit every pair.
const Lines=preload("res://scripts/chapters/steam_traces.gd")
const Frost=preload("res://shaders/steam_edge.gdshader")
var pencil=preload("res://scripts/ui/steam_pencil.gd").new()
var panes=[]
var rows=[]
var ids=[0,0]
var shown=[]
var seen={}
var elapsed=[.0,.0]
var selected=-1
var inside=-1
var hold=.0
var paired=false
var last_size=Vector2.ZERO
var open=false

func build(parent):
	for i in 2:
		var node=MeshInstance3D.new()
		node.name="StillWest" if i==0 else "StillEast"
		node.mesh=QuadMesh.new()
		node.material_override=ShaderMaterial.new()
		node.material_override.shader=Frost
		node.material_override.set_shader_parameter("seed",2.168+1.535*i)
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(node)
		panes.append(node)

func begin(g):
	paired=false
	rows=Lines.read(g.read)
	if not rows:return
	if not panes:build(g.mist)
	ids=resolve(rows,g.read.get("sill_pair",[]))
	selected=-1
	inside=-1
	hold=.0
	open=true
	seen.clear()
	shown.clear()
	for side in 2:
		# First contact makes this shape distinct. The next contact
		# turns it over, without requiring a full round of memories.
		shown.append(false)
		ink(side)
		panes[side].show()
		elapsed[side]=.0
		panes[side].material_override.set_shader_parameter("wake",.0)
	g.ui.steam=self
	g.ui.date_time=.0
	resize(g.ui.size)

static func resolve(options,keys):
	var result=[0,0]
	if keys.size()==2:
		for i in 2:
			for j in options[i].size():
				if options[i][j].id==keys[i]:result[i]=j
	return result

func resize(size):
	last_size=size
	var half=.815*maxf(1.27,size.x/maxf(1.,size.y))
	for i in 2:
		# The two latches are 1.11 m from the centre, on the room side
		# of the pane. Wide screens expose more of the wall, not more glass.
		var inner=.604 if i==0 else .633
		var w=clampf(half-inner-.018,.247,1.167-inner)
		panes[i].mesh.size=Vector2(w,1.13)
		panes[i].position=Vector3((inner+w*.5)*(-1. if i==0 else 1.),-.012,.004)
		panes[i].material_override.set_shader_parameter("aspect",1.13/w)

func chosen(i):
	return rows[i][ids[i]]

func ink(i):
	panes[i].material_override.set_shader_parameter("sketch",pencil.get_mask(chosen(i).id))
	panes[i].material_override.set_shader_parameter("offset_glass",1. if chosen(i).id=="hoop" else .0)
	elapsed[i]=.0

func close(g):
	if not open:return
	open=false
	for node in panes:node.hide()
	g.ui.steam=null
	rows=[]
	g.mist.held=false

func hit(p):
	var at=(p-last_size*.5)*1.63/last_size.y
	for i in 2:
		if absf(at.x-panes[i].position.x)<=panes[i].mesh.size.x*.5 and absf(at.y)<.511:return i
	return -1

func select(g,i,by=1):
	if (shown[i] or by<0) and rows[i].size()>1:
		ids[i]=posmod(ids[i]+by,rows[i].size())
		ink(i)
	selected=i
	shown[i]=true
	var row=chosen(i)
	if not seen.has(row.id+str(i)):
		var voice=row.line.split("|")
		g.ui.remember(voice[0],voice[1])
		seen[row.id+str(i)]=true
	g.snd.fx("paper",-20.,.83+.07*i,g.mist.position+Vector3(.0,.0,1.-i*2.))

func knock(g):
	if hold>.0:return
	g.read["sill_pair"]=[chosen(0).id,chosen(1).id]
	paired=true
	hold=2.83
	g.term.event(g,"knock_twice")
	g.saves.remember_walk(g,true)

func input(g,ev,k):
	if k==KEY_F:
		knock(g)
		return true
	if k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:
		select(g,0 if k in [KEY_LEFT,KEY_A] else 1,-1 if ev.shift_pressed else 1)
		return true
	if not ev is InputEventMouse:return false
	inside=hit(ev.position)
	if not ev is InputEventMouseButton:return false
	if not ev.pressed:return false
	if inside<0 or g.mist.held:return false
	select(g,inside,-1 if ev.button_index in [MOUSE_BUTTON_RIGHT,MOUSE_BUTTON_WHEEL_UP] else 1)
	return true

func step(ui,dt):
	if last_size!=ui.size:resize(ui.size)
	hold=maxf(.0,hold-dt)
	for i in 2:
		elapsed[i]+=dt
		var mat=panes[i].material_override
		var age=elapsed[i]
		var glow=1. if i==inside or i==selected else .0
		if chosen(i).id=="hoop":
			var offset=1.
			if shown[i]:offset=1.-smoothstep(.34,1.47,age) if ui.bob else .0
			mat.set_shader_parameter("offset_glass",offset)
		mat.set_shader_parameter("hot",glow)
		mat.set_shader_parameter("wake",minf(1.,age*(2.63 if shown[i] else 1.134)))
		mat.set_shader_parameter("hold",maxf(.0,sin((2.83-hold)*12.96))*smoothstep(2.18,2.67,hold))

func draw(ui):
	var d=ui.press
	var w=ui.size.x
	var h=ui.size.y
	var n=27 if ui.large else 24
	var voice=chosen(selected).line.get_slice("|",1) if selected>=0 else ""
	if hold>.0:voice="这一张，夹在车票前头。"
	ui.draw_texture_rect(ui.grad,Rect2(.0,h-194.,w,195.),false,Color(1.,1.,1.,.937))
	if voice!="":
		d.print_ink(ui,voice,Vector2(w*.5,h-103.),n+2,d.CHALK,d.hand,1,3,w*.923)
	for i in 2:
		var x=w*.5+h*panes[i].position.x/1.63
		var label=chosen(i).title if shown[i] else ("家那边" if i==0 else "同桌")
		var name=("←  "+label) if i==0 else (label+"  →")
		var c=Color("ffe6ae") if i==selected or inside==i else Color("ede9d7")
		d.print_ink(ui,name,Vector2(x,h*.716),n,c,d.hand,1,3,h*panes[i].mesh.size.x*.54)
	# The arrows belong on the glass. Keep a single invitation under
	# the player's drawing and leave room for the answer on the line above.
	var baseline=h-48.
	var aside=Color(d.MILK,.88)
	if hold<=.0:
		var keys="左键   画两笔       右键   擦掉"
		if selected>=0:keys="F   敲两下，留一张"
		d.print_ink(ui,keys,Vector2(w*.5,baseline),n-2,aside,d.hand,1,2,w*.6)
	d.print_ink(ui,"E   离开",Vector2(w*.932,baseline),n-2,aside,d.hand,2,2,w*.152)
