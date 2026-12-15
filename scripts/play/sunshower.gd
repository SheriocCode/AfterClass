extends RefCounted
# The hose is a moving emitter. Each drop keeps the velocity it had as it left
# the nozzle. The three furrows count landings, not the position of the cursor.
const N=420
const GRAVITY=Vector3(0,-9.81,0)
const NOZZLE=Vector3(-7.948,1.054,-5.793)
const ROWS=[-3.375,-5.472,-7.483]
const COLORS=["南瓜","豆角","向日葵"]
var holder
var drops
var arc
var pipe
var patch=[]
var velocity=PackedVector3Array()
var place=PackedVector3Array()
var life=PackedFloat32Array()
var rng=RandomNumberGenerator.new()
var cursor=0
var wet=[0.,0.,0.]
var open=.0
var lots=0.
var aim=Vector2.ZERO
var demand=Vector2.ZERO
var assist=false
var time=.0
var bow=.0
var done=.0

func build(g):
	if holder:return
	var w=g.room
	var land=g.north.land
	rng.seed=2721
	holder=w.pivot(Vector3.ZERO,land.root)
	pipe=w.pivot(NOZZLE,holder)
	w.tube(Vector3.ZERO,Vector3(0,0,.51),.047,"3f756b",pipe)
	for i in 3:
		w.tube(Vector3(0,0,.014+.008*i),Vector3(0,0,.02+.008*i),.052,"789e7c",pipe)
	drops=MultiMeshInstance3D.new()
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	var pebble=SphereMesh.new()
	pebble.height=2.
	pebble.radius=1.
	pebble.radial_segments=6
	pebble.rings=3
	var spray=StandardMaterial3D.new()
	spray.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	spray.vertex_color_use_as_albedo=true
	spray.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	pebble.material=spray
	mm.mesh=pebble
	mm.use_colors=true
	mm.instance_count=N
	velocity.resize(N)
	place.resize(N)
	life.resize(N)
	for i in N:
		var tint=Color("b1dbdf").lerp(Color("fff7cc"),rng.randf())
		tint.a=rng.randf_range(.45,.86)
		mm.set_instance_color(i,tint)
	drops.multimesh=mm
	drops.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(drops)
	arc=MeshInstance3D.new()
	arc.mesh=QuadMesh.new()
	arc.mesh.size=Vector2(5.92,2.973)
	arc.rotation.y=PI*.5
	arc.position=Vector3(-10.122,1.503,-5.435)
	arc.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rainbow=ShaderMaterial.new()
	rainbow.shader=preload("res://shaders/spray.gdshader")
	rainbow.set_shader_parameter("grain",w.grain_map)
	arc.material_override=rainbow
	holder.add_child(arc)
	for z in ROWS:
		var shadow=w.oval(-10.504,.042,z,.861,.053,.814,"5d4e3d",land.root)
		shadow.hide()
		patch.append(shadow)
	holder.hide()

func begin(g,play):
	build(g)
	assist=false
	demand=Vector2(.0,.0)
	aim=demand
	open=.0
	bow=.0
	done=.0
	cursor=0
	time=.0
	lots=.0
	for i in 3:wet[i]=.0
	life.fill(-1.)
	for i in N:drops.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(0,-12.,0.)))
	arc.material_override.set_shader_parameter("strength",.0)
	holder.show()
	g.hold_view(g.north.land.P+Vector3(-7.174,-.09,-5.482),g.north.land.P+Vector3(-11.561,1.247,-5.45),61.)
	play.line(g,"赵小满","捏住管口。往有太阳的地方喷。",2.931)

func input(g,play,ev,key,click):
	if done>.0:
		if (key==KEY_ENTER or click or key==KEY_SPACE) and done>3.2:play.finish(g)
		return
	if ev is InputEventMouseMotion:demand+=ev.relative*Vector2(-.005,-.0031)*g.sens
	if key==KEY_E:
		assist=not assist
		play.down=assist
	elif key==KEY_ENTER:play.down=not play.down
	elif key==KEY_SPACE or click:assist=false

func fly(g,play,dt,v):
	lots+=dt*(243.+open*163.)*open
	while lots>=1.:
		lots-=1.
		var i=cursor
		cursor=(cursor+1)%N
		velocity[i]=v+Vector3(rng.randf_range(-.643,.593),rng.randf_range(-.562,.639),rng.randf_range(-.738,.754))
		life[i]=rng.randf()*.015
		place[i]=NOZZLE+velocity[i]*life[i]
	for i in range(N):
		if life[i]<.0:continue
		var p=place[i]
		var speed=velocity[i]
		var basis=Basis.looking_at(speed.normalized(),Vector3.UP)
		var radius=.0067+.0028*sin(i*4.238)
		var length=lerpf(.048,.009,smoothstep(.063,.52,life[i]))
		drops.multimesh.set_instance_transform(i,Transform3D(basis.scaled_local(Vector3(radius,radius,length)),p))
		var next=p+speed*dt+GRAVITY*(dt*dt*.5)
		if p.y>.664 and next.y<=.664 and next.x< -10.279:
			for j in 3:
				if wet[j]<1. and absf(ROWS[j]-next.z)<.747:
					wet[j]=minf(1.,wet[j]+.0061)
					if wet[j]>=1.:
						patch[j].show()
						g.snd.fx("splash",-19.,1.01+j*.219)
						play.line(g,"赵小满",["哎，叶子底下还藏着一个！","我奶奶叫这个架豆王。","好像都在朝你这边看。"][j],2.141)
						g.read["north_water"]=g.read.get("north_water",0)|(1<<j)
					break
		life[i]+=dt
		if next.y<.13 or life[i]>1.5:
			life[i]=-1.
			drops.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(0,-12.,0.)))
		else:
			place[i]=next
			velocity[i]=speed+GRAVITY*dt

func step(g,play,dt):
	time+=dt
	if assist:
		var row_id=wet.find(wet.min())
		for i in [1,0,2]:
			if wet[i]<1.:
				row_id=i
				break
		demand=Vector2(ROWS[row_id]+5.472,.37)
		play.down=true
	elif done<=.0:
		var motion=play.axis()
		demand-=motion*dt*2.541
	demand=demand.clamp(Vector2(-2.403,-.733),Vector2(2.448,1.309))
	aim=aim.lerp(demand,1.-exp(-dt*6.344))
	open=move_toward(open,1. if play.down or done>.0 else .0,dt*4.67)
	g.north.sounds.mist=open
	var target=Vector3(-11.133,.644+aim.y,-5.472+aim.x)
	var interval=.763
	var v=(target-NOZZLE)/interval-GRAVITY*interval*.5
	pipe.look_at(pipe.global_position+v,Vector3.UP)
	fly(g,play,dt,v)
	var total=wet[0]+wet[1]+wet[2]
	var want=clampf(total*.293+.092*open+.073*maxf(.0,aim.y),.0,1.)
	bow=lerpf(bow,want,1.-exp(-dt*2.15))
	arc.material_override.set_shader_parameter("strength",bow)
	if total>=2.999 and done<=.0:
		g.read["north_bow"]=true
		g.north.film.take(g,"rainbow")
		g.snd.fx("splash",-14.,1.136)
		done=.0001
		assist=false
		play.line(g,"赵小满","周远，别动。你袖口上也有一截。",3.163)
	if done>.0:
		done+=dt
		demand=Vector2(sin(done*1.916)*1.743,.87)
		if done>5.92:play.finish(g)

func words():
	if done>0.:return "F  关水"
	if assist:return "小满举着管子        E  自己来        F  关水"
	if time>5. and wet.min()<1.:
		var remaining=[]
		for i in 3:
			if wet[i]<1.:remaining.append(COLORS[i])
		return "没浇到的    "+"  ".join(remaining)+"         按住左键或空格    E  一起浇    F  关水"
	return "鼠标或 WASD  改方向      按住左键或空格  喷水      E  一起浇      F  关水"

func leave(g):
	holder.hide()
	g.north.sounds.mist=.0
	if done>.0:return ["周远|她捏着我袖口往自己那边拽了拽。","赵小满|嗯，过来了。","周远|什么？","赵小满|彩虹。","周远|她没松手。我也没往回抽。"]
	return ["赵小满|浇多少算多少，别溅镜头上了。","周远|取景框上那块黑的，进水了吗。","赵小满|去年就有。我一着急，还以为拍进去块乌云。"]
