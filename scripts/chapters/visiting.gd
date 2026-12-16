extends RefCounted
# Something is waiting to be counted. The stool moves only where it cannot be
# seen, along a narrow strip to one side of the aisle. It is never a gate.
const PLACES={"row":Vector3(58.244,0.,-1.777),"door":Vector3(61.776,0.,-13.624)}
const FORMAL=[
	"远然|少了一只胶皮脚。我把座位条折了三回，给它垫上。",
	"!count_board",
	"校内广播|高二三班，应到四十八。实到四十八。",
	"父亲|远然家长，到。",
	"!also_here","小时候的远然|到！",
	"远然|……我没张嘴。","远然|牌子又往前翻了一下。"]
const PORCH=[
	"远然|我把椅子挪到门口，给他留了一条进门的缝。",
	"远然|爸，你咋不进去坐？",
	"父亲|在里头，一叫你的名字我就想站起来。",
	"父亲|在这儿好。能听见。",
	"!count_step",
	"校内广播|最后一位家长，到了。",
	"远然|门底下，那道光缺了一小截。"]
var frame
var chair
var shadow
var body
var tags=[]
var ground=[]
var bulbs=[]
var board
var rails=[]
var dial
var digit
var current=7
var end_count=7
var roll_time=0.
var active=false
var carrying=false
var placed=""
var life=0.
var quiet=.0
var moves=0
var scrape=0.
var progress=.0
var prompt=false
var origin_pose
var carried=0.
var skid=[]
var old_pos
var trail=0
var hold_start=Transform3D()
var hint=false
var red
var light
var heel
var folded
var count_view=false
var wiggle=.0

func prepare(g):
	if frame:return
	var w=g.room
	w.kit("Borrowed06")
	frame=w.pivot(Vector3.ZERO,w.yard)
	chair=w.module("Overtime",Vector3(59.286,0,4.8),frame)
	folded=w.module("Wedge",Vector3.ZERO,chair)
	folded.hide()
	body=w.solid(59.286,.47,4.8,.476,.946,.475)
	body.disabled=true
	for i in [-1,1]:
		var tag=w.ink("临  时  座",0,.775,-.24+i*.047,.063,"8d352b",PI if i<0 else 0.,0,chair)
		tag.font=g.ui.press.sign
		tags.append(tag)
	light=w.lamp(-.22,.812,.183,.866,"ffc27c",1.766,chair)
	light.light_specular=.025
	shadow=w.pivot(Vector3.ZERO,frame)
	var foot=MeshInstance3D.new()
	var disc=CylinderMesh.new()
	disc.radial_segments=15
	disc.rings=1
	disc.height=.001
	disc.top_radius=.343
	disc.bottom_radius=.347
	foot.mesh=disc
	var stain=StandardMaterial3D.new()
	stain.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	stain.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	stain.albedo_color=Color("131a233a")
	foot.material_override=stain
	foot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shadow.add_child(foot)
	foot.position=Vector3(.026,.005,.09)
	for i in 36:
		var chalk=w.box(0,.003,0,.017,.002,.24,"b49c7c",frame)
		chalk.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		chalk.hide()
		skid.append(chalk)
	for key in PLACES:
		var spot=w.module("Unclaimed",PLACES[key],frame)
		var at_door=key=="door"
		spot.rotation.y=-.354 if at_door else 1.069
		var s=w.ink("门    外" if at_door else "第 七 排",0,.015,.019,.137,"ffe4bc",0,-PI/2,spot)
		s.font=g.ui.press.hand
		s.no_depth_test=false
		var glow=w.lamp(0,.563,.104,.615,"ffd085" if at_door else "f5e6ca",1.71,spot)
		glow.light_specular=.01
		bulbs.append(glow)
		ground.append(spot)
	# Set this just in front of the luminous gap so only the light is occluded.
	heel=w.pivot(Vector3(61.817,.057,-14.3995),frame)
	for h in [-1.,1.]:
		var blot=w.box(h*.167,0.,0.,.189 if h>0 else .143,.176,.008,"291e1a",heel)
		var patch=StandardMaterial3D.new()
		patch.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		patch.albedo_color=Color("271e19")
		blot.material_override=patch
		blot.rotation.z=.063*h
	heel.hide()
	board=w.module("Attendance",Vector3(64.122,0.,-12.503),frame)
	board.rotation.y=-.371
	# A footprint for the two castors and a higher rail for the panel.
	for sign_x in [-1.,1.]:
		var rail=w.solid(1.16*sign_x,.645,0.,.234,1.29,.821)
		rail.disabled=true
		rails.append([rail,rail.position])
	var crossbar=w.solid(0.,1.813,0.,3.039,.668,.343)
	crossbar.disabled=true
	rails.append([crossbar,crossbar.position])
	var head=w.ink("家  长  到  会  情  况",0,2.725,.166,.232,"ffefca",0.,0.,board)
	head.font=g.ui.press.header
	head.shaded=false
	for i in [-1,1]:
		for h in [-1,1]:
			var lab=w.ink(("实" if h==-1 else "到") if i>0 else ("应" if h==-1 else "到"),i*.151,1.998-h*.192,.17,.199,"4b2c22",0.,0.,board)
			lab.font=g.ui.press.header
	# Slot numbers are printed large enough to read from the signing table.
	for i in 4:
		var face=w.module("CountTile",Vector3([-1.091,-.571,.571,1.091][i],1.99,.178),board)
		var glyph=w.ink("4847"[i],0,0,.026,.605,"ffeace" if i<3 else "f1b278",0.,0.,face)
		glyph.font=g.ui.press.sign
		glyph.shaded=false
		w.box(0,0,.028,.419,.016,.003,"393935",face)
		if i==3:
			dial=face
			digit=glyph
	var glimmer=w.lamp(.025,2.59,.641,1.67,"ffe7bf",3.602,board)
	glimmer.light_specular=.032
	red=w.lamp(.44,2.07,.743,.0,"f72d1a",3.581,board)
	red.light_specular=.013
	red.hide()
	frame.hide()

func start(g):
	if count_view:
		count_view=false
		g.focusing=false
	if active:return
	prepare(g)
	active=true
	frame.show()
	position_board(false)
	placed=g.read.get("seat_for","")
	carrying=false
	current=7
	end_count=7
	roll_time=0.
	life=0.
	moves=0
	scrape=0.
	quiet=.26
	prompt=false
	hint=false
	chair.position=Vector3(59.286,.0,clampf(g.player.position.z+6.2,1.216,8.13))
	chair.rotation=Vector3(0.,PI+.119,0.)
	for trail_dot in skid:trail_dot.hide()
	old_pos=chair.position
	trail=0
	red.hide()
	heel.hide()
	position_legs()
	carried=.0
	wiggle=.0
	shadow.show()
	digit.text="7"
	digit.modulate=Color("f1b278")
	dial.rotation.x=.0
	body.set_deferred("disabled",false)
	if placed!="":
		chair.position=PLACES[placed]
		anchor(g,false)
	else:
		for s in ground:s.hide()
		for t in tags:
			t.text="临  时  座"
			t.shaded=true
		g.snd.fx("chair",-10,.62,chair.global_position)

func end():
	if not active:return
	active=false
	frame.hide()
	for pair in rails:pair[0].set_deferred("disabled",true)
	body.set_deferred("disabled",true)
	carrying=false
	prompt=false

func position_board(centre):
	board.rotation.y=.041 if centre else -.371
	board.position=Vector3(60.073,0.,-12.836) if centre else Vector3(64.122,0.,-12.503)
	for pair in rails:
		pair[0].transform=board.transform*Transform3D(Basis.IDENTITY,pair[1])
		pair[0].set_deferred("disabled",false)

func position_legs():
	body.position=Vector3(chair.position.x,.469,chair.position.z)
	shadow.position=Vector3(chair.position.x,0,chair.position.z)

func visible_to(g):
	# Width as well as centre: a rear leg must not take a step on screen.
	if g.eye.is_position_in_frustum(chair.position+Vector3.UP*.514):return true
	for h in [.08,.947]:
		for x in [-.29,.29]:
			for z in [-.29,.29]:
				if g.eye.is_position_in_frustum(chair.position+Vector3(x,h,z)):return true
	return false

func next_value(g,num):
	end_count=num
	roll_time=.52
	g.snd.fx("tick",-7,.723,dial.global_position)

func tick(g,dt):
	if not active:return
	if roll_time>0.:
		roll_time=maxf(0.,roll_time-dt)
		if roll_time<=.26 and current!=end_count:
			current=end_count
			digit.text=str(current)
			digit.modulate=Color("ff8b6a" if current==9 else "fff0c4")
			g.snd.fx("tin",-10,.658,dial.global_position)
		dial.rotation.x=(.26-roll_time)*PI/.52+(-PI*.5 if roll_time<=.26 else PI*.5)
	if current==9:
		red.show()
		red.light_energy=lerpf(red.light_energy,.694,1.-exp(-dt*4.))
	if heel.visible:
		heel.position.x=lerpf(heel.position.x,61.543,1.-exp(-dt*1.67))

func waiting_for(g):
	if not active or g.west.active or g.phase!="receipt" or placed!="":return false
	return true

func action(g):
	prompt=false
	if not waiting_for(g):return
	if carrying:
		var place=destination(g)
		if place!="":
			prompt=true
			g.ui.action="把椅子留在门外" if place=="door" else "搬回第七排"
		elif g.active!="":
			g.ui.action=g.spots[g.active][1]+"    ·    F 放下椅子"
		elif g.ui.hint_time<=0. and carried<12.:
			g.ui.tip("F  放下椅子      H  看看哪儿空着",3.9)
	elif g.active=="":
		var dir=chair.position+Vector3(0,.611,0)-g.eye.global_position
		if dir.length()<2.725 and dir.normalized().dot(-g.eye.global_basis.z)>.772:
			prompt=true
			g.ui.action="搬起这把椅子"
		elif not hint and dir.length()<3.08:
			g.ui.tip("椅子腿在蹭地。    F  搬起来看看",4.13)
			hint=true

func help(g):
	if carrying:g.ui.tip("对着粉笔印放好。第七排缺一把，四〇二门外也能坐。",6.5)
	elif g.heard:g.ui.tip("往家门那边走，是签字的桌子。过道上有把椅子。",6.)
	else:g.ui.tip("签字桌在前面，录音机在来路上。那把椅子怎么挪到过道上了？",6.3)

func destination(g):
	for id in PLACES:
		var delta:Vector3=PLACES[id]-g.player.position
		if delta.length()>2.06:continue
		var front=-g.eye.global_basis.z
		front.y=.0
		if delta.length()<.55 or front.normalized().dot(delta.normalized())>.59:return id
	return ""

func step(g,dt,walked):
	if not waiting_for(g):return
	life+=dt
	if carrying:
		carried+=dt
		wiggle=lerpf(wiggle,minf(walked*46.,1.) if g.bob else .0,1.-exp(-dt*8.))
		var sine=sin(g.step*5.4)
		var m=tan(deg_to_rad(g.eye.fov*.5))/tan(deg_to_rad(33.))
		var pose=Transform3D(Basis.from_euler(Vector3(.066+sin(life*2.7)*.012,-.271+wiggle*sine*.046,.079+wiggle*cos(g.step*4.6)*.041)),Vector3(.413*m,-1.248*m,.0))
		pose.origin.z=-.749
		pose.origin.y+=.772*(m-1.)+.011*sine*wiggle
		pose=pose.scaled(Vector3.ONE*.472)
		var target=g.eye.global_transform*pose
		var ease=smoothstep(0.,.358,carried)
		chair.global_transform=hold_start.interpolate_with(target,ease)
		for i in bulbs.size():bulbs[i].light_energy=.96+.158*sin(life*2.8+i)
		return
	quiet=maxf(0.,quiet-dt)
	if quiet>0. or visible_to(g):return
	var at=g.player.position
	var apart=chair.position-at
	if apart.length()<1.687:return
	# Stay outside the clear central corridor, including when the player
	# walks back past us. Movement is paced by the sound of the four feet.
	var dest=Vector3(59.286,0.,clampf(at.z+.37,-10.572,9.76))
	if absf(apart.z)<1.544:return
	if scrape<=0.:
		moves+=1
		scrape=.372
		progress=0.
		g.snd.fx("chair",-9,.576+.178*abs(sin(moves*5.17)),chair.global_position)
	scrape=maxf(.0,scrape-dt)
	var t=1.-scrape/.372
	var now=smoothstep(.0,1.,t)
	var d=minf((now-progress)*1.441,absf(apart.z)-1.536)
	if dest.distance_to(chair.position)<.035:
		scrape=.0
		quiet=.52
		return
	chair.position=chair.position.move_toward(dest,d)
	chair.rotation.y=PI+.104*sin(3.*life)
	progress=now
	position_legs()
	if old_pos.distance_to(chair.position)>.245:
		for x in [-.208,.208]:
			var chalk=skid[trail%skid.size()]
			chalk.position=chair.position+Vector3(x,.006,.0)
			chalk.rotation.y=.031*sin(life*2.7)
			chalk.show()
			trail+=1
		old_pos=chair.position
	if scrape<=0.:
		quiet=.216
		g.snd.fx("key",-16,1.13,chair.global_position)

func interact(g):
	if not waiting_for(g):return false
	if carrying:
		var site=destination(g)
		if site!="":
			settle(g,site)
			return true
		if g.active in ["rewind","receipt"]:put_back(g)
		return false
	if prompt:
		lift(g)
		return true
	return false

func shortcut(g):
	if carrying:
		if destination(g)!="":settle(g,destination(g))
		else:put_back(g)
	elif g.player.position.distance_to(chair.position)<2.52:lift(g)
	else:g.ui.tip("声音停了。回头看看过道。",3.)

func lift(g):
	origin_pose=chair.transform
	hold_start=chair.global_transform
	carried=.0
	carrying=true
	body.set_deferred("disabled",true)
	shadow.hide()
	light.light_energy=.0
	for s in ground:s.show()
	for t in tags:t.text="机 修 二 班"
	g.snd.fx("chair",-9,.824)
	g.snd.fx("key",-13,1.221)
	g.ui.action=""
	g.ui.tip("蓝袖头没干。第七排和门口，都有粉笔印。",6.3)
	g.active=""

func put_back(g):
	carrying=false
	chair.transform=origin_pose
	for t in tags:t.text="临  时  座"
	for s in ground:s.hide()
	shadow.show()
	position_legs()
	quiet=1.
	body.set_deferred("disabled",false)
	light.light_energy=.866
	g.snd.fx("chair",-13,.814,chair.global_position)
	g.ui.hint_time=.0
	g.ui.action=""
	prompt=false

func settle(g,site):
	placed=site
	g.read["seat_for"]=site
	g.saves.remember_walk(g)
	carrying=false
	prompt=false
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.guide=Vector2.ZERO
	var begin=chair.global_transform
	g.locked=true
	g.ui.dot=false
	g.active=""
	var from_player=g.player.position
	var from_yaw=g.player.rotation.y
	var from_pitch=g.eye.rotation.x
	var from_fov=g.eye.fov
	g.player.velocity=Vector3.ZERO
	var at=Vector3(59.947,0,-.973) if site=="row" else Vector3(60.632,0,-11.924)
	var rel=PLACES[site]+Vector3(0,.71-1.58,0)-at
	var yaw=atan2(-rel.x,-rel.z)
	var pitch=atan2(rel.y,Vector2(rel.x,rel.z).length())
	var finish=Transform3D(Basis(Vector3.UP,-.293 if site=="door" else 2.726),PLACES[site])
	var move=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	var arc=func(s):
		g.player.position=from_player.lerp(at,s)
		g.player.rotation.y=lerp_angle(from_yaw,yaw,s)
		g.eye.rotation.x=lerp_angle(from_pitch,pitch,s)
		g.eye.fov=lerpf(from_fov,59.,s)
		var blend=begin.interpolate_with(finish,s)
		blend.origin.y+=sin(s*PI)*.303
		chair.global_transform=blend
	move.tween_method(arc,.0,1.,.778).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await move.finished
	anchor(g,true)
	g.ui.dot=true
	g.locked=false
	g.room.face_cards(chair.position)
	g.timeline=(PORCH if site=="door" else FORMAL).duplicate()
	g.pending="receipt"
	g.advance()

func anchor(g,play):
	chair.position=PLACES[placed]
	chair.rotation.y=-.293 if placed=="door" else 2.726
	shadow.show()
	position_legs()
	body.set_deferred("disabled",false)
	light.light_energy=.678
	for s in ground:s.hide()
	for t in tags:
		t.text="远 然 家 长"
		t.shaded=false
		t.modulate=Color("9a3524")
	folded.visible=placed=="row"
	# On their way past the desk the player saw this board on its right.
	# Like the chair it only changes places when out of view.
	if placed=="row":position_board(true)
	if play:
		if placed=="door":next_value(g,8)
		g.snd.fx("chair",-8,.701,chair.global_position)
		g.snd.fx("key",-17,1.12,chair.global_position)
	else:
		heel.visible=placed=="door"
		current=8 if placed=="door" else 9
		digit.text=str(current)
		digit.modulate=Color("ff8b6a" if current==9 else "fff0c4")

func show_board(g):
	# A single glance from the actual player's position. Never move the eye
	# through the furniture. Cut directly when the camera movement is off.
	g.locked=true
	g.focusing=true
	count_view=true
	var delta=board.global_position+Vector3(.011,1.907,.064)-g.eye.global_position
	var initial=g.player.rotation.y
	var up=g.eye.rotation.x
	var lens=g.eye.fov
	var glance=func(t):
		g.player.rotation.y=lerp_angle(initial,atan2(-delta.x,-delta.z),t)
		g.eye.rotation.x=lerp_angle(up,atan2(delta.y,Vector2(delta.x,delta.z).length()),t)
		g.eye.fov=lerpf(lens,21.4,smoothstep(.42,1.,t))
	if g.bob:
		var move=g.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
		move.tween_method(glance,.0,1.,.88).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await move.finished
	else:
		glance.call(1.)
		await g.get_tree().process_frame
	g.locked=false
	next_value(g,8)
	g.advance()

func hear_step(g):
	heel.show()
	g.snd.fx("step",-8,.637,heel.global_position)

func recall(g,id):
	var site=g.read.get("seat_for","")
	if site=="" or id!="father":return
	var a=g.timeline.find("!remember_call")
	if a<0:return
	var lines=["远然|爸，刚才点名，你答到没？","父亲|想答，给人抢了。","远然|谁呀？","父亲|听声儿像你小时候。你妈老说你隔着两排房都能听见。"]
	if site=="door":
		lines=["远然|爸，上回叫你来签字，你在门口坐了多久？","父亲|不长。","远然|不长是多久？","父亲|从你们讲到第三篇阅读，一直到你们下晚自习。","父亲|那道题我都听懂了。"]
	g.timeline=g.timeline.slice(0,a)+lines+g.timeline.slice(a)
