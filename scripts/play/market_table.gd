extends RefCounted
# A shared camera and input hand-off. Pressing X never commits a draft.
const Shop=preload("res://scripts/world/market.gd")
const Work=preload("res://scripts/play/noon_work.gd")
const Markup=preload("res://scripts/ui/noon_notes.gd")
var room
var mode=""
var pose=[]
var pins=[]
var count=0
var focus=0
var draft=[]
var undo=[]
var picked=-1
var drag=-1
var echo=false
var saw=false
var cursor=-1
var cloth=preload("res://scripts/play/treadle.gd").new()
var elapsed=.0
var over=-1
var hand=Markup.new()
var moves=0
var near=false

func begin(g,r,kind):
	room=r
	mode=kind
	pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible,g.room.env.fog_density,r.sun.light_energy,r.kitchen.light_energy]
	g.player.velocity=Vector3.ZERO
	g.girl.hide()
	g.ui.dot=false
	g.ui.game=self
	g.ui.hint_time=.0
	g.ui.action=""
	g.ui.caption=""
	g.ui.band=""
	g.ui.date_time=.0
	g.focusing=true
	g.room.env.fog_density=.008
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	drag=-1
	picked=-1
	over=-1
	cursor=-1
	elapsed=.0
	echo=false
	saw=false
	moves=0
	focus=0
	near=false
	match mode:
		"chairs":
			draft=g.read.get("noon_seats",Work.START).duplicate()
			undo=[]
			room.move_stools(draft,true)
			for label in room.names:label.hide()
			room.lift=-1
			room.drawer.hide()
			room.arrange_crease({})
			g.snd.fx("chair",-18.,1.14)
		"beads":
			count=g.read.get("noon_count",0)
			room.count(count,true)
			g.snd.fx("tin",-17.,1.428)
		"sew":cloth.start(room)
	compose(g)
	g.ui.queue_redraw()

func compose(g):
	var lower=maxf(1.,(16./9.)/(g.ui.size.x/g.ui.size.y))
	var v=66.
	match mode:
		"chairs":
			g.place(Shop.HERE+Vector3(.0,1.396,.804),Shop.HERE+Vector3(.0,.248,.027))
			v=71.
		"beads":
			g.place(Shop.HERE+Vector3(1.918,-.113,-.329),Shop.HERE+Shop.ABA+Vector3(.0,-.073,0.))
			v=58.
		"sew":
			var a=Shop.NEEDLE
			g.place(Shop.HERE+a+Vector3(.105,-1.014,.377),Shop.HERE+a+Vector3(.068,.016,.082))
			v=46.
	g.eye.fov=rad_to_deg(2.*atan(tan(deg_to_rad(v*.5))*lower))
	project(g)

func project(g):
	pins.clear()
	if mode=="chairs":
		for i in 6:
			pins.append(g.eye.unproject_position(Shop.HERE+Shop.perch(i)+Vector3(.0,.356,.0)))
	elif mode=="beads":
		for bead in room.beads:pins.append(g.eye.unproject_position(bead.global_position))

func cancel_press():
	drag=-1
	cloth.release()

func step(g,dt):
	elapsed+=dt
	if mode=="sew":cloth.feed(g,room,dt)
	if mode=="chairs":
		room.lift=picked
		var amount=1. if echo else 0.
		var k=1.-exp(-dt*5.27)
		g.room.env.fog_density=lerpf(g.room.env.fog_density,.006+.031*amount,k)
		g.room.env.fog_light_color=Color("a9b6a5").lerp(Color("2e3d52"),amount)
		room.sun.light_energy=lerpf(room.sun.light_energy,pose[5]*(1.-.79*amount),k)
		g.ui.lens.set_shader_parameter("fright",.259*amount)
	compose(g)

func close(g,commit):
	cancel_press()
	g.room.env.fog_light_color=Color("a9b6a5")
	room.sun.light_energy=pose[5]
	room.kitchen.light_energy=pose[6]
	g.room.env.fog_density=pose[4]
	g.ui.lens.set_shader_parameter("fright",.0)
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.girl.visible=pose[3]
	g.focusing=false
	g.ui.dot=true
	g.ui.game=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	var answer=""
	if commit:
		match mode:
			"sew":
				g.read.noon_stitch=cloth.trace.duplicate()
				answer="seam_"+Work.pocket(g.read)
			"beads":
				g.read.noon_count=count
				answer="bead_"+("four" if count==4 else ("five" if count==5 else "other"))
			"chairs":
				g.read.noon_seats=draft.duplicate()
				if saw:g.read.noon_rank=true
				answer="leave_seats"
	for label in room.names:label.show()
	room.aftermath(g.read)
	room=null
	mode=""
	g.snd.fx("paper",-18.,.782)
	if answer.is_empty():
		g.timeline=[]
		g.advance()
	else:
		g.saves.remember_walk(g)
		g.play_lines(answer)

func show_order(g,on):
	echo=on
	for i in 6:
		var mark=room.pale[i]
		mark.visible=on
		if on:mark.text="周  远" if i==1 else "第 "+str(36+i)+" 名"
	if on:
		g.snd.fx("bell",-19.,.687)
		saw=true

func lift(g):
	picked=draft.find(focus)
	if picked>=0:g.snd.fx("chair",-17.,1.165)

func settle(g):
	if picked<0:return
	if draft[picked]!=focus:
		undo.append(draft.duplicate())
		draft=Work.swap(draft,picked,focus)
		room.move_stools(draft)
		show_order(g,false)
		g.snd.fx("tin",-18.,1.31)
		moves+=1
	picked=-1
	drag=-1

func layout_input(g,ev,k,click):
	if ev is InputEventMouseMotion or click:
		var nearest=-1
		var distance=INF
		for i in pins.size():
			for point in [pins[i],g.eye.unproject_position(Shop.HERE+Shop.perch(i)+Vector3(0.,.645,-.503))]:
				var d=(point-ev.position).length()
				if d<distance and d<g.ui.size.x*.064:
					distance=d
					nearest=i
		near=nearest!=-1
		if near:
			focus=nearest
			if click:
				if picked<0:
					lift(g)
					if picked>=0:drag=focus
				else:settle(g)
	if ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT and not ev.pressed:
		if drag>=0 and drag!=focus and near:settle(g)
		drag=-1
	if k in [KEY_W,KEY_S,KEY_UP,KEY_DOWN]:focus=(focus+3)%6
	if k in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:focus=posmod(focus+(1 if k==KEY_D or k==KEY_RIGHT else -1),6)
	if k in [KEY_SPACE,KEY_ENTER]:
		if picked==-1:lift(g)
		else:settle(g)
	if k==KEY_F:
		if echo:undo_move(g)
		else:
			picked=-1
			drag=-1
			undo.append(draft.duplicate())
			draft=Work.LEDGER.duplicate()
			room.move_stools(draft)
			show_order(g,true)
	if k==KEY_Z:undo_move(g)
	if k==KEY_E:
		if picked>=0:settle(g)
		else:close(g,true)

func undo_move(g):
	if picked>=0:
		picked=-1
		drag=-1
		return
	if undo.size():
		draft=undo.pop_back()
		show_order(g,false)
		room.move_stools(draft)
		g.snd.fx("chair",-17.,.926)

func set_count(g,n):
	count=clampi(n,0,9)
	room.count(count)
	g.snd.fx("green_bead",-18.,.693+.073*count)
	moves+=1

func counter_input(g,ev,k,click):
	if ev is InputEventMouseMotion or click:
		cursor=-1
		var distance=INF
		for i in pins.size():
			var d=(ev.position-pins[i])*Vector2(.541,1.)
			if d.length()<distance and d.length()<g.ui.size.x*.022:
				distance=d.length()
				cursor=i
		if click and cursor!=-1:
			if cursor==4:set_count(g,(count+5)%10)
			else:
				var one=4-cursor
				set_count(g,count-count%5+(one-1 if count%5>=one else one))
	if k in [KEY_A,KEY_DOWN,KEY_LEFT,KEY_S]:set_count(g,count-1)
	if k in [KEY_D,KEY_UP,KEY_RIGHT,KEY_W]:set_count(g,count+1)
	if k==KEY_SPACE:set_count(g,(count+5)%10)
	if k==KEY_F:set_count(g,0)
	if k==KEY_E or k==KEY_ENTER:close(g,true)

func input(g,ev,k,click):
	if ev is InputEventMouse:
		over=hand.hit(g.ui,self,ev.position)
		if click and over>=0:
			k=hand.controls(self)[over][0]
			click=false
		elif ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_RIGHT and ev.pressed:k=KEY_Z
	if k==KEY_X or k==KEY_C:
		close(g,false)
		return
	match mode:
		"chairs":layout_input(g,ev,k,click)
		"beads":counter_input(g,ev,k,click)
		"sew":
			if k in [KEY_E,KEY_ENTER] and cloth.finished():close(g,true)
			else:cloth.input(g,room,ev,k,click)

func draw(u):hand.draw(u,self)
