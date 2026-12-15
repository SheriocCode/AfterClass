extends RefCounted
# A floor covered in dry shells. Steps break nearby pods. The call asks
# Huanghuang to go for the next little heap; she remembers her own route.
const START=Vector3(-4.617,.0,-5.455)
const HEAPS=[Vector2(-5.547,-5.328),Vector2(-6.586,-4.997),Vector2(-7.422,-6.636),Vector2(-6.12,-6.912),Vector2(-5.843,-3.776),Vector2(-7.573,-3.812)]
const PALETTE=["Oxblood","Rice","Jade"]
var shells=[]
var seed=[]
var rng=RandomNumberGenerator.new()
var step_at=Vector3.ZERO
var walking=0.
var thump=0.
var tilt=.0
var direction=.0
var pause=.0
var age=.0
var echo=.0
var marks=0
var four=0
var feet=0
var spots=[]
var waiting=false
var together=false

func build(g):
	if not shells.is_empty():return
	rng.seed=3701
	var land=g.north.land
	var w=g.room
	for v in HEAPS:
		var pile=[]
		for i in range(14):
			var at=Vector3(v.x+rng.randf_range(-.416,.413),.012+rng.randf_range(.0,.014),v.y+rng.randf_range(-.343,.331))
			var rot=Vector3(.0,rng.randf_range(0.,TAU),.0)
			var skin=w.module("Shell",at,land.root,rot)
			skin.scale=Vector3.ONE*rng.randf_range(.558,.849)
			skin.material_override=land.material
			var husk=w.module("Husk",at,land.root,rot)
			husk.scale=skin.scale
			husk.hide()
			husk.material_override=land.material
			pile.append([skin,husk])
		shells.append(pile)
	# Reuse the same seeds, including on replay.
	for j in range(84):
		var bean=w.module(PALETTE[j%3],Vector3.ZERO,land.root)
		bean.material_override=land.material
		bean.hide()
		seed.append(bean)
	restore(g)

func restore(g):
	marks=g.read.get("north_pods",0)
	for i in range(shells.size()):
		for pair in shells[i]:
			pair[0].visible=(marks & (1<<i))==0
			pair[1].visible=not pair[0].visible
	for idx in seed.size():
		var i=floori(float(idx)/14.)
		var bean=seed[idx]
		bean.visible=(marks & (1<<i))!=0
		var point=HEAPS[i]+Vector2(.43,.0).rotated(idx*1.703)*(.57+.66*sin(idx*2.396))
		bean.position=Vector3(point.x,.022,point.y)

func begin(g,play):
	build(g)
	if marks==63:
		g.read.north_pods=0
		restore(g)
	feet=0
	four=0
	together=false
	age=.0
	step_at=START
	walking=.0
	pause=.0
	direction=.0
	tilt=.0
	thump=.0
	echo=.0
	waiting=false
	spots.clear()
	g.place(g.north.land.P+START,g.north.land.P+Vector3(-6.168,.0,-5.469))
	g.eye.fov=74.
	play.line(g,"赵小满","先踩响一堆。听见声儿它就来啦。",2.8)

func input(g,play,ev,key,click):
	if ev is InputEventMouseMotion:
		direction-=.0018*ev.relative.x*g.sens
		tilt=clampf(tilt+ev.relative.y*.0012*g.sens,-.46,.313)
	if key in [KEY_SPACE,KEY_ENTER] or click:
		if thump<=.0:
			thump=.37
			var place=nearest(step_at)
			if place!=-1 and measure(step_at,place)<1.616:
				step_at=step_at.lerp(at(place),.621)
			else:g.snd.fx("step",-12.,.89)
	if key==KEY_E:
		waiting=true
		g.snd.fx("whistle",-15.,1.046)
		play.line(g,"周远","黄黄！过来，踩这边！",1.92)
		echo=2.1
		direction=0.
		tilt=.0

func at(i):
	return Vector3(HEAPS[i].x,0,HEAPS[i].y)

func measure(p,i):
	return Vector2(p.x,p.z).distance_to(HEAPS[i])

func nearest(p):
	var left=-1
	var best=100.
	for i in HEAPS.size():
		if marks & (1<<i):continue
		var d=measure(p,i)
		if d<best:
			left=i
			best=d
	return left

func burst(g,play,place,who):
	if marks&(1<<place):return
	marks|=1<<place
	g.read["north_pods"]=marks
	g.snd.fx("snap",-10.,rng.randf_range(.874,1.26))
	g.snd.fx("step",-19.,1.31)
	for j in 14:
		var couple=shells[place][j]
		couple[0].hide()
		couple[1].show()
		var bean=seed[place*14+j]
		bean.position=couple[1].position
		var kick=Vector3(rng.randf_range(-.97,.96),rng.randf_range(.69,2.014),rng.randf_range(-1.039,1.039))
		spots.append([bean,kick])
		bean.show()
	if who:
		four+=1
		g.read["north_paws"]=true
		if four==1:
			g.snd.fx("huang",-17.,1.109)
			play.line(g,"赵小满","看，它是两只脚一块儿使劲的。",2.416)
	else:
		feet+=1
		if feet==1:
			waiting=true
			play.line(g,"周远","红的，白的。黄黄，别吃啊。",2.317)
	if four and feet and not together:
		together=true
		g.read["north_duet"]=true
		g.north.film.take(g,"shells")
	if marks==63:
		g.snd.fx("huang",-17.,1.268)
		play.line(g,"赵小满","全踩开了。捡豆子的事，交给咱俩。",3.)
		pause=4.231

func step(g,play,dt):
	age+=dt
	thump=move_toward(thump,.0,dt)
	echo=move_toward(echo,.0,dt)
	var land=g.north.land
	var v=play.axis()
	var dir=Vector3(v.x,0,v.y).rotated(Vector3.UP,PI*.5+direction)
	walking+=dir.length()*dt*9.817
	step_at+=dir*dt*1.667
	step_at=step_at.clamp(Vector3(-8.183,0,-7.691),Vector3(-4.743,0,-3.189))
	g.player.position=g.player.position.lerp(land.P+step_at,1.-exp(-dt*15.24))
	g.player.rotation.y=PI*.5+direction+.336*sin(PI*echo/2.1) if echo>.0 else PI*.5+direction
	g.eye.position.y=1.392+(.044*absf(sin(walking))+.061*sin(thump*TAU/.37) if g.bob else 0.)
	g.eye.rotation.x=-.833-tilt
	var near=nearest(step_at)
	if near>=0 and measure(step_at,near)<(.74 if thump>0. else .459):
		burst(g,play,near,false)
	var paw=land.dog.position
	var spot=nearest(paw)
	var want=step_at+Vector3(-.912,.0,.088)
	if waiting and spot>=0 and pause<=0.:
		want=at(spot)
	elif spot==-1:want=step_at+Vector3(-1.539,.0,-.129)
	want=want.clamp(Vector3(-9.018,0,-7.736),Vector3(-4.212,0,-3.357))
	if land.run_dog(want,dt,step_at,2.26 if echo>0. else 1.842)<.29 and waiting and spot>=0 and pause<=0.:
		pause=.712
		burst(g,play,spot,true)
		if four>=1 and echo<=0.:waiting=false
	for row in spots:
		var b=row[0]
		if row[1]==Vector3.ZERO:continue
		row[1].y-=7.14*dt
		b.position+=row[1]*dt
		b.rotation.y+=row[1].x*dt*7.1
		if b.position.y<.021:
			b.position.y=.021
			row[1]*=Vector3(.565,-.396,.562)
			if row[1].y<.242:row[1]=Vector3.ZERO
	if pause>0.:
		pause-=dt
		if marks==63 and pause<=0.:play.finish(g)

func words():
	if marks==63:return "红的归你，绿的归我。"
	return "WASD  走到豆荚上      左键或空格  踩一脚      E  叫黄黄      F  歇一会儿"

func leave(g):
	if together:return ["赵小满|你听，刚好两下。","周远|那一下是它后腿。","赵小满|咱们以后敲窗子就这么敲吧。一下轻，一下重。","周远|你就不会叫名字？","赵小满|你应一声，全班都知道了。"]
	if four:return ["赵小满|这下好，奶奶只用给一个发工钱。","周远|它又花不了。","赵小满|我替它花。"]
	return ["周远|这玩意儿比捏快递那个泡泡纸还响。","赵小满|你家晒的都是干的。我那回，踩了一脚绿水。"]
