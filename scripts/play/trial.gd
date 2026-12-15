extends RefCounted
# The old camera is really mounted behind the counter. Layer 19 is the same
# physical store, plus the seats. The player camera can never draw that layer.
const GUEST=19
const TUBE=18
const SCREEN=Vector3(2.407,1.358,-1.104)
const EYE=Vector3(1.602,0,-1.124)
var origin=Vector3.ZERO
var view
var film
var guests=[]
var television
var count=1
var behind=false
var ticker=0.
var compact=0.
var old=[]
var hint=0.
var jumps=0

func build(g,room,nodes,center):
	origin=center
	g.eye.set_cull_mask_value(GUEST,false)
	for j in 3:
		var chair=nodes["Guest"+str(j)]
		chair.position=[Vector3(-.04,0,1.126),Vector3(-1.026,0,1.478),Vector3(.972,0,1.398)][j]
		chair.rotation.y=[.06,.16,-.15][j]
		chair.layers=1<<(GUEST-1)
		chair.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var tag=g.room.ink(["周远家长","赵小满家长","周远"][j],.0,1.299,.032,.164 if j!=1 else .147,"802d27",PI,0,chair)
		tag.font=g.ui.press.sign
		tag.shaded=false
		tag.layers=chair.layers
		guests.append(chair)
	view=SubViewport.new()
	view.size=Vector2i(480,360)
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	view.gui_disable_input=true
	room.add_child(view)
	var camera=Camera3D.new()
	camera.fov=44.
	camera.far=21.
	camera.near=.108
	camera.set_cull_mask_value(TUBE,false)
	view.add_child(camera)
	camera.global_position=origin+Vector3(-.217,2.515,-2.573)
	camera.look_at(origin+Vector3(.097,1.228,1.432))
	camera.current=true
	television=MeshInstance3D.new()
	television.mesh=QuadMesh.new()
	television.mesh.size=Vector2(.819,.611)
	television.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	television.position=SCREEN
	television.rotation.y=-PI/2.
	television.layers=1<<(TUBE-1)
	film=ShaderMaterial.new()
	film.shader=preload("res://shaders/trial_tape.gdshader")
	film.set_shader_parameter("monitor",view.get_texture())
	television.material_override=film
	room.add_child(television)

func show_count(n):
	count=clampi(n,1,3)
	for i in guests.size():guests[i].visible=i<count
	ticker=0.

func refresh(g,dt):
	if not view or DisplayServer.get_name()=="headless":return
	ticker-=dt
	if ticker>0:return
	ticker=.105
	if g.eye.is_position_behind(origin+SCREEN):return
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	film.set_shader_parameter("flutter",Time.get_ticks_msec()*.001)

func begin(g):
	old=[g.player.position,g.player.rotation.y,g.eye.rotation.x,g.eye.fov,g.girl.position,g.girl.rotation.y]
	g.girl.position=origin+Vector3(.602,0,-.142)
	g.girl.rotation.y=1.443
	g.girl.update_contact()
	g.ui.game=self
	g.ui.dot=false
	g.ui.date_time=0.
	g.ui.hint_time=0.
	g.focusing=true
	behind=false
	jumps=0
	hint=5.4
	sight(g)
func sight(g):
	if behind:
		g.hold_view(origin+EYE,origin+Vector3(.08,1.069,1.451),68.)
	else:g.hold_view(origin+EYE,origin+SCREEN,53.)
	compact=.0
	ticker=0.

func flip(g):
	if compact<.22:return
	behind=not behind
	g.snd.fx("chair" if behind else "key",-20.,.885)
	if not behind:
		jumps=mini(2,jumps+1)
		show_count(1+jumps)
		if jumps==2 and not g.read.has("trial_row"):
			g.snd.fx("bell",-25.,.671)
			g.read.trial_row=true
	sight(g)

func step(g,dt):
	compact+=dt
	hint-=dt
func cancel_press():pass
func input(g,ev,key,click):
	if key in [KEY_E,KEY_C,KEY_ENTER]:
		g.player.position=old[0]
		g.player.rotation.y=old[1]
		g.eye.rotation.x=old[2]
		g.eye.fov=old[3]
		g.girl.position=old[4]
		g.girl.rotation.y=old[5]
		g.girl.update_contact()
		g.ui.game=null
		g.ui.dot=true
		g.focusing=false
		if jumps==2:
			g.play_lines("trial_end")
		else:g.play_lines("trial_stop")
		return
	if key in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT,KEY_SPACE] or click:flip(g)

func draw(u):
	var d=u.press
	var h=u.size.y
	var w=u.size.x
	var pos=Vector2(w*.5,h-106)
	u.draw_texture_rect(u.grad,Rect2(0,h-243,w,243),false)
	var a=["有人把我爸的名字，写成了我。","我爸旁边又添了一把。","第三把椅子，留给我。"][jumps]
	if behind:a="门口什么都没有。" if jumps==0 else "还是空的。"
	if compact>.64 and compact<4.71:d.print_ink(u,a,pos,29,d.CHALK,d.hand,1,2)
	if hint>0 or compact<4.7:
		d.print_ink(u,"空格   "+("再看电视" if behind else "回头看门")+"           E   挪开眼",pos+Vector2(0,61),23,d.CHALK,d.narrow,1,1)
	else:d.print_ink(u,"E   挪开眼",pos+Vector2(0,61),20,Color(d.CHALK,.68),d.narrow,1,1)
