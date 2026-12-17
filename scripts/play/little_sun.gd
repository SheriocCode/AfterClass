extends RefCounted
# No countdown or correct hiding place. The boy can spend as long as he
# likes feeding one hen, even after the egg is in plain sight.
const Stable=preload("res://scripts/world/horse_stall.gd")
const FLOOR=[Vector3(-1.353,.007,.612),Vector3(.03,.007,.837),Vector3(1.073,.007,.489)]
const INK=Color("fff2c6")
const MINT=Color("cae0c6")
var sun=Vector2(.572,.398)
const LAUNCH=Vector3(.363,.819,1.763)
var land=Stable.new()
var phase=""
var t=.0
var stride=.0
var fed=0
var pick=2
var near_flower=true
var aim=FLOOR[2]
var seed=FLOOR[2]
var dest=Vector3.ZERO
var pecked=false
var mark=Vector2.ZERO
var uv=Vector2.ZERO
var angle=.0
var rolled=.0
var bright=.0
var bathed=.0
var held={}
var traced=false
var wake=.0
var lifted=Vector3.ZERO
var place=Vector3.ZERO

static func valid(r):
	if r.has("patch_shell"):
		var hold=r.patch_shell
		if not hold is Dictionary or not hold.has_all(["step","count","light","flower","grip","turn","feet"]):return false
		if not r.get("patch_crate") is bool or not r.patch_crate:return false
		if r.has("patch_stable") or r.has("patch_warm") or r.has("patch_rice") or r.has("patch_light"):return false
		if hold.step not in ["offer","raise","choose"] or not hold.count is int or hold.count not in [1,2,3]:return false
		if not hold.flower is bool or not hold.light is bool or (hold.step=="offer" and hold.light):return false
		if not hold.turn is float or not is_finite(hold.turn) or absf(hold.turn)>TAU:return false
		if not hold.grip is Vector2 or not hold.grip.is_finite() or not Rect2(.2,.238,.596,.342).has_point(hold.grip):return false
		return hold.feet is Vector3 and hold.feet.is_finite() and absf(hold.feet.x)<1.53 and hold.feet.y==.0 and absf(hold.feet.z)<1.12
	if not r.has("patch_warm"):return not r.has("patch_rice") and not r.has("patch_light") and not r.has("patch_stable")
	if not r.get("patch_crate") is bool or not r.patch_crate or not r.get("patch_stable") is bool or not r.patch_stable:return false
	if r.patch_warm not in ["flower","paw"] or not r.get("patch_light") is bool:return false
	var count=r.get("patch_rice")
	return count is int and count in [1,2,3]

func switch_to(id):
	phase=id
	t=.0

func cancel_press():
	held.clear()

func begin(g):
	land.enter(g)
	g.ui.game=self
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.dot=false
	cancel_press()
	pick=2
	aim=FLOOR[pick]
	fed=0
	stride=.0
	bathed=.0
	wake=.0
	traced=false
	near_flower=true
	switch_to("offer")
	mark=land.over(g,aim)
	preload("res://scripts/audio/vegetables.gd").fill(g.snd)
	preload("res://scripts/audio/feathers.gd").prepare(g.snd)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	angle=.0
	uv=Vector2(.446,.551)
	if not g.read.has("patch_shell"):return
	var hold=g.read.patch_shell
	fed=hold.count
	traced=hold.light
	near_flower=hold.flower
	land.bird.position=hold.feet
	var dir=hold.feet-land.BASKET
	land.bird.rotation.y=atan2(dir.x,dir.z)
	land.strut(.0,.0,.0)
	if hold.step=="raise":
		lift(g)
		angle=hold.turn
		rolled=angle
		uv=hold.grip
		land.illumine(g,uv,angle,.0)
	elif hold.step=="choose":visit(g)

func fold(g):
	var r=g.read
	r.erase("patch_stable")
	if not fed:return
	var where=phase if phase in ["offer","raise","choose"] else ("choose" if phase=="tuck" else "offer")
	var grip=uv.clamp(Vector2(.201,.239),Vector2(.791,.577))
	r["patch_shell"]={"step":where,"count":mini(fed,3),"light":traced,"flower":near_flower,
		"grip":grip,"turn":fposmod(angle,TAU),"feet":land.bird.position}

func finish(g,save):
	if save:
		var r=g.read
		r.erase("patch_shell")
		r["patch_warm"]="flower" if near_flower else "paw"
		r["patch_light"]=traced
		r["patch_rice"]=mini(fed,3)
		var reply=[]
		if near_flower:
			reply=["远然|我记得是把蛋放在这儿，挨着这朵花。","陈小满|怎么是五个瓣儿？底下还吊着一个呢。","远然|第六瓣我缝不回去，让白白咬走了。"]
		else:
			reply=["远然|我都听见小鸡动了。笃。笃。","陈小满|再听一会儿。","远然|白白睡着了，后腿还在跑，爪子一下下踢木头。"]
		if traced:reply.append("远然|那块黑乎乎的，我以为是眼睛，拿袖口一蹭就掉了。")
		if fed>1:reply.append("陈小满|可把你忙坏了，两头都得照顾。")
		reply.append_array(["陈小满|最后孵出来了么？","远然|第二天没找着。早饭有一碗鸡蛋羹。","陈小满|就这个蒸的？","远然|我也问了。奶奶拿筷子一划，问我哪边多。","远然|我一说完，她就把多的那边舀走了。","陈小满|给谁了？","远然|给我。"])
		match r.get("tile_first",""):
			"rim":reply.append("陈小满|我说你怎么光往我这边点醋呢。")
			"middle":reply.append("陈小满|中间鼓起来那块儿，今天全归我了。")
			"sister":reply.append("陈小满|今天多的那勺，轮到你妹妹了。")
		g.timeline=reply+g.timeline
	else:fold(g)
	cancel_press()
	land.leave(g)
	phase=""
	g.ui.game=null
	g.ui.dot=true
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func point(g,pos):
	var ray=g.eye.project_ray_normal(pos)
	if ray.y>=-.01:return
	var floor_point=g.eye.global_position-land.P
	floor_point+=ray*((.007-floor_point.y)/ray.y)
	var a=Vector3(clampf(floor_point.x,-1.416,1.389),.007,clampf(floor_point.z,.341,.848))
	var delta=a-land.BASKET
	if delta.length()<.691:a=land.BASKET+delta.normalized()*.691
	aim=a
	mark=land.over(g,aim)

func toss(g):
	seed=aim
	land.grain.position=LAUNCH
	land.grain.show()
	var path=seed-land.bird.position
	path.y=.0
	var dir=path.normalized() if path.length()>.12 else Vector3.FORWARD
	dest=seed-dir*.296
	if dest.distance_to(land.BASKET)<.416 or dest.z>.889 or absf(dest.x)>1.476:
		dest=seed-(seed-land.BASKET).normalized()*.245
	dest.y=.0
	pecked=false
	switch_to("rice")
	g.snd.fx("wetleaf",-15.,1.25)

func lift(g):
	switch_to("raise")
	cancel_press()
	angle=.03
	rolled=angle
	uv=Vector2(.446,.551)
	bright=.0
	land.camera(g,land.HAND,land.TURN,46.)
	sun=land.over(g,land.GAP)/g.ui.size
	land.illumine(g,uv,angle,bright)
	g.snd.fx("slack",-17.,1.16)

func visit(g):
	switch_to("choose")
	cancel_press()
	land.shell.set_shader_parameter("lit",.0)
	land.bedside(g)
	place=land.location(near_flower)
	lifted=land.BOX+Vector3(.184,.348,.641)
	land.m.LittleSun.position=lifted
	land.m.LittleSun.rotation=Vector3(.238,-.24,.056)
	mark=land.over(g,place)

func input(g,e,key,click):
	if key==KEY_X:
		finish(g,phase=="listen")
		return
	var accept=key in [KEY_E,KEY_ENTER,KEY_KP_ENTER]
	var right=key in [KEY_RIGHT,KEY_D]
	var left=key in [KEY_LEFT,KEY_A]
	var mouse=e is InputEventMouseMotion or click
	match phase:
		"offer":
			if left or right or key==KEY_TAB:
				pick=posmod(pick+(-1 if left else 1),FLOOR.size())
				aim=FLOOR[pick]
				mark=land.over(g,aim)
			if mouse:point(g,e.position)
			if fed>0 and (accept or (click and e.position.distance_to(land.over(g,land.resting.origin))<g.ui.size.y*.115)):
				lift(g)
			elif click or key==KEY_SPACE or accept:toss(g)
		"raise":
			if e is InputEventKey and e.keycode in [KEY_A,KEY_D,KEY_W,KEY_S,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
				if not e.pressed:held.erase(e.keycode)
				elif key!=0:
					held[key]=true
					uv+=motion()*.021
			if mouse:uv=(e.position/g.ui.size).clamp(Vector2(.201,.239),Vector2(.791,.577))
			if key==KEY_SPACE or click:angle+=1.243
			if key==KEY_F:uv=sun
			if accept:visit(g)
		"choose":
			if mouse:
				var pos=e.position
				near_flower=pos.distance_to(land.over(g,land.location(true)))<pos.distance_to(land.over(g,land.location(false)))
			elif left or right:near_flower=right
			elif key in [KEY_TAB,KEY_SPACE]:near_flower=not near_flower
			place=land.location(near_flower)
			mark=land.over(g,place)
			if accept or click:
				g.snd.fx("wetleaf",-21.,.734)
				switch_to("tuck")
		"listen":
			if accept or click or key==KEY_SPACE:finish(g,true)

func motion():
	var h=int(held.has(KEY_D) or held.has(KEY_RIGHT))-int(held.has(KEY_A) or held.has(KEY_LEFT))
	var v=int(held.has(KEY_S) or held.has(KEY_DOWN))-int(held.has(KEY_W) or held.has(KEY_UP))
	return Vector2(h,v).normalized()

func follow(g,dt):
	var bird=land.bird
	var a=0.
	var b=0.
	match phase:
		"rice":
			var f=minf(1.,t/.363)
			land.grain.position=LAUNCH.lerp(seed,f)+Vector3.UP*(1.166*f*(1.-f))
			land.grain.rotation=Vector3(TAU*f,f*PI,f*TAU)
			bird.rotation.y=lerp_angle(bird.rotation.y,atan2(dest.x-bird.position.x,dest.z-bird.position.z),minf(1.,dt*5.46))
			if f>=1.:
				switch_to("run")
				g.snd.fx("calling_hen",-12.8,1.-.071*(fed%3),land.bill.global_position)
				g.snd.fx("slack",-20.,1.681)
		"run":
			var path=dest-bird.position
			var gap=path.length()
			var dir=path if gap>.153 else seed-dest
			bird.rotation.y=lerp_angle(bird.rotation.y,atan2(dir.x,dir.z),minf(1.,dt*12.3))
			bird.position=bird.position.move_toward(dest,dt*1.256)
			b=smoothstep(.0,.136,gap)
			var prev=stride
			stride+=dt*21.
			if int(stride/PI)>int(prev/PI):g.snd.fx("wetleaf",-24.,1.7)
			if gap<.023:
				bird.position=dest
				switch_to("peck")
		"peck":
			bird.rotation.y=lerp_angle(bird.rotation.y,atan2(seed.x-dest.x,seed.z-dest.z),minf(1.,dt*17.63))
			a=smoothstep(.062,.241,t)*(1.-smoothstep(.287,.514,t))
			if t>=.213 and not pecked:
				pecked=true
				land.grain.hide()
				g.snd.fx("firmhead",-15.,1.641)
				fed+=1
			if t>.656:
				switch_to("offer")
	land.strut(a,b,stride)
	if phase=="offer" and fed>0:
		var point_at=aim-bird.position
		land.bill.rotation.y=clampf(angle_difference(bird.rotation.y,atan2(point_at.x,point_at.z)),-.866,.866)*.8+.112*sin(land.clock*2.373)

func step(g,dt):
	t+=dt
	if phase in ["offer","rice","run","peck"]:
		follow(g,dt)
		mark=land.over(g,aim)
	elif phase=="raise":
		uv=(uv+motion()*dt*.352).clamp(Vector2(.201,.239),Vector2(.791,.577))
		sun=land.over(g,land.GAP)/g.ui.size
		var d=(uv-sun)*Vector2(g.ui.size.x/g.ui.size.y,1.)
		bright=move_toward(bright,1.-smoothstep(.075,.286,d.length()),dt*4.9)
		if bright>.817:
			bathed+=dt
			if bathed>.48 and not traced:
				g.snd.fx("wetleaf",-19.,1.113)
				traced=true
		rolled=move_toward(rolled,angle,dt*4.073)
		land.illumine(g,uv+Vector2(.0017*sin(t*2.9),.0039*cos(t*3.3)),rolled+.081*sin(t*1.44),bright)
	elif phase=="choose":
		mark=land.over(g,place)
		lifted=lifted.lerp(place+Vector3(.0,.105,.18),minf(1.,dt*8.))
		land.m.LittleSun.position=lifted
	elif phase=="tuck":
		var mix=smoothstep(.0,.597,t)
		var egg=land.m.LittleSun
		egg.position=lifted.lerp(place,mix)+Vector3.UP*sin(PI*mix)*.041
		egg.rotation.z=-1.118*mix
		if t>.659:
			g.snd.fx("loosehead",-19.,.691)
			switch_to("listen")
			g.snd.fx("warm_breath",-10.6,.942 if near_flower else 1.05,land.m.Snout.global_position)
	elif phase=="listen":
		wake=smoothstep(.054,.462,t)*(1.-smoothstep(1.173,2.496,t))
		if not near_flower:
			var a=sin(t*8.)*wake
			land.m.LittleSun.position=place+Vector3(.013*a,.002,0.)
			land.m.LittleSun.rotation.z=-1.118+a*.436
	if land.egg_shade.visible:
		var shadow_y=.074 if near_flower else .067
		land.egg_shade.position=Vector3(land.cloth.to_local(land.m.LittleSun.global_position).x,shadow_y,.166 if near_flower else .237)
	land.breathe(dt,wake)

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var y=u.size.y
	var foot=y-minf(y*.059,39.)
	var line=""
	var keys=""
	match phase:
		"offer":
			line="水库后头的马圈里，已经没有马了。" if fed==0 else ("笸箩里头露出一小块白的。" if fed==1 else "我一抬手，它就跟着我往这头转。")
			keys="挪动鼠标或按 ← →    空格 撒米    "+("E  捡蛋    " if fed else "")+"X  回院里"
			var r=y*.017
			u.draw_arc(mark,r,-.183,2.993,12,INK,2.,true)
			u.draw_circle(mark,2.,INK)
		"rice","run","peck":
			line="喔，喔，喔，来。"
		"raise":
			line="看得见蛋黄吗？" if not traced else "……有个黑点儿。它也跟着我转。"
			keys="移动或方向键 对光    空格 转一转    F 举高    E 去找白白    X 回院里"
		"choose":
			line="白白，你挪一点儿。"
			keys="← →  挑个地方      E  轻轻放下      X  回院里"
			u.draw_arc(mark,y*.037,.21,2.96,19,INK,2.,true)
			d.print_ink(u,"小红花" if near_flower else "爪子边",mark+Vector2(.0,y*.096),24 if u.large else 21,INK,d.hand,1,4)
		"tuck":line="嘘。"
		"listen":
			line="白白，你别翻身啊。" if near_flower else "白白，你还在跑哪儿呢。"
			keys="E   把被角掖好"
	u.draw_texture_rect(u.grad,Rect2(.0,y-157.,x*2.,158.),false,Color.WHITE)
	d.print_ink(u,line,Vector2(x,foot-43.),29 if u.large else 25,INK,d.hand,1,4,x*1.837)
	if keys!="":d.print_ink(u,keys,Vector2(x,foot),23 if u.large else 21,MINT,d.hand,1,3,x*1.924)
