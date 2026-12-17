extends RefCounted
# A real mitten in the snow court. The light is a point on the wire.
# Two strokes survive in the book, independent of the size of the screen.
const Court=preload("res://scripts/world/snow_court.gd")
const MAX_DOTS=160
const GOLD=Color("ffdda2")
const SNOW=Color("ffeede")
const MINT=Color("ccd9ce")
const ROOF=[Vector2(.093,.594),Vector2(.103,.311),Vector2(.187,.185),Vector2(.308,.282),Vector2(.385,.271),Vector2(.4,.116),Vector2(.425,.129),Vector2(.428,.281),Vector2(.548,.327),Vector2(.62,.232),Vector2(.736,.323),Vector2(.838,.228),Vector2(.917,.342),Vector2(.925,.597)]
const START=Vector2(.223,.531)
const ARROWS=[KEY_W,KEY_A,KEY_S,KEY_D,KEY_UP,KEY_LEFT,KEY_DOWN,KEY_RIGHT]
var pose=[]
var screen=Vector2.ZERO
var rect=Rect2()
var pointer=START
var first=false
var mine=PackedVector2Array()
var hers=PackedVector2Array()
var pressed={}
var down=false
var phase=""
var t=.0
var elapsed=.0
var sweep=.0
var pen=Vector2.ZERO
var hand
var red
var coal
var sparks=[]
var rng=RandomNumberGenerator.new()
var ambient=null

static func valid(r):
	if not r.has("yard_glow"):return true
	var mark=r.yard_glow
	if not r.get("yard_spark",false) is bool or not r.get("yard_spark",false):return false
	if not mark is Array or mark.size()!=2 or not mark[0] is bool:return false
	if not mark[1] is PackedVector2Array or mark[1].size()<2 or mark[1].size()>MAX_DOTS:return false
	for p in mark[1]:
		if not p.is_finite() or p.x<.0 or p.x>1. or p.y<.0 or p.y>1.:return false
	return true

# For any endpoint, even at the edge of the window, her lantern hangs inside.
static func answer(sister_first:bool,line:PackedVector2Array):
	if sister_first:
		var roof=PackedVector2Array()
		for i in ROOF.size()-1:
			for j in 6:
				var off=Vector2(.0019*sin(13*i-2.*j),.0038*sin(i+3.*j))
				roof.append(ROOF[i].lerp(ROOF[i+1],j/6.)+off)
		roof.append(ROOF[-1])
		return roof
	var tip=line[-1]
	var x=clampf(tip.x,.079,.921)
	var y=minf(tip.y+.211,.758)
	var pts=PackedVector2Array([tip,Vector2(x,y-.122),Vector2(x-.024,y-.119),Vector2(x+.025,y-.12),Vector2(x,y-.108)])
	for i in 27:
		var a=i*TAU/26.-PI*.5
		pts.append(Vector2(x+.066*cos(a),y+.107*sin(a)))
	for rib in [-1.,1.,-.12]:
		for i in range(1,12):
			var a=i*PI/11.
			pts.append(Vector2(x+.034*rib*sin(a),y+(1. if rib==1. else -1.)*.107*cos(a)))
	pts.append(Vector2(x+.022,y+.111))
	pts.append(Vector2(x-.022,y+.116))
	for i in 3:
		pts.append(Vector2(x-.018+.016*i,y+.136))
		pts.append(Vector2(x-.023+.015*i,y+.183+.031*(i%2)))
		pts.append(Vector2(x-.015+.015*i,y+.134))
	return pts

static func trace(painter,pts,box,ink,width,portion=1.,glow=false):
	if pts.size()<2 or portion<=.0:return
	var n=clampf(portion,.0,1.)*(pts.size()-1)
	var line=PackedVector2Array()
	for i in floori(n)+1:line.append(box.position+pts[i]*box.size)
	if n>floorf(n):line.append(box.position+pts[floori(n)].lerp(pts[ceili(n)],n-floorf(n))*box.size)
	if line.size()<2:return
	if glow:
		painter.draw_polyline(line,Color(ink,.133),width*4.67,true)
		painter.draw_polyline(line,Color(ink,.239),width*2.09,true)
	painter.draw_polyline(line,ink,width,true)
	painter.draw_circle(line[-1],width,ink,true,-1,true)

func begin(g):
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	g.hold_view(Court.P+Vector3(5.317,-.179,-6.136),Court.P+Vector3(-1.734,2.348,-7.751),54.)
	g.ui.game=self
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.action=""
	g.ui.dot=false
	var court=g.yard.land
	hand=court.parts.EmberBlue
	red=court.parts.EmberRed
	coal=court.ember
	ambient=g.snd.loop("coals",-38.)
	ambient.pitch_scale=1.731
	rng.seed=13012
	elapsed=.0
	size_for(g.ui.size)
	start_over()
	move(g,.0)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func size_for(size):
	screen=size
	var w=minf(screen.x*.692,screen.y*1.137)
	var extent=Vector2(w,w*.48)
	rect=Rect2(screen*Vector2(.50,.419)-extent*.5,extent)

func start_over():
	first=false
	mine.clear()
	hers.clear()
	sparks.clear()
	cancel_press()
	pointer=START
	t=.0
	sweep=.0
	phase="ready"

func cancel_press():
	pressed.clear()
	down=false

func place(point):
	pointer=point.clamp(Vector2.ZERO,Vector2.ONE)
	if not down:return
	if mine.is_empty() or pointer.distance_to(mine[-1])>.012:
		if mine.size()>=MAX_DOTS:
			# Keep both ends when a child goes round the yard more than once.
			var small=PackedVector2Array()
			for i in range(0,mine.size(),2):small.append(mine[i])
			mine=small
		mine.append(pointer)

func take(g):
	if phase not in ["ready","mine"]:return
	if not down:g.snd.fx("tick",-24.,1.48)
	phase="mine"
	down=true
	place(pointer)

func give(g):
	cancel_press()
	hers=answer(first,mine)
	pointer=hers[0]
	t=.0
	sweep=.0
	phase="hers"
	g.snd.fx("paper",-24.,1.38)

func lower():
	phase="together"
	t=.0
	cancel_press()

func lift(g):
	if mine.is_empty():return
	# A dot can be the only thing written in a window.
	if mine.size()==1:
		mine.append(mine[0]+Vector2(.003 if mine[0].x<.5 else -.003,.0))
	if first:lower()
	else:give(g)

func input(g,e,k,click):
	if k==KEY_X:finish(g,false);return
	if k==KEY_R:start_over();return
	var ok=k in [KEY_E,KEY_ENTER,KEY_SPACE]
	if phase=="together":
		if click or ok:finish(g,true)
		return
	if phase=="hers":return
	if k==KEY_F and phase=="ready":
		first=true
		give(g)
		return
	if k==KEY_F and phase=="mine" and mine.is_empty():
		mine=PackedVector2Array([Vector2(.416,.429),Vector2(.578,.453),Vector2(.518,.488),Vector2(.483,.753)])
		lift(g)
		return
	if k in ARROWS:pressed[k]=true
	if e is InputEventKey and not e.pressed:
		pressed.erase(e.keycode)
		if e.keycode==KEY_SPACE and down:lift(g)
		return
	if e is InputEventMouseMotion and (down or e.relative.length()>.2):
		place((e.position-rect.position)/rect.size)
	elif click:
		if down:lift(g)
		else:
			place((e.position-rect.position)/rect.size)
			take(g)
	elif e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed and down:lift(g)
	elif ok:
		if down or not mine.is_empty():lift(g)
		else:take(g)

func axis():
	return Vector2(int(pressed.has(KEY_D) or pressed.has(KEY_RIGHT))-int(pressed.has(KEY_A) or pressed.has(KEY_LEFT)),int(pressed.has(KEY_S) or pressed.has(KEY_DOWN))-int(pressed.has(KEY_W) or pressed.has(KEY_UP))).normalized()

func step(g,dt):
	if screen!=g.ui.size:size_for(g.ui.size)
	t+=dt
	elapsed+=dt
	if phase=="hers":
		sweep=smoothstep(.0,1.,clampf((t-.288)/2.631,.0,1.))
		var a=sweep*(hers.size()-1)
		pointer=hers[floori(a)].lerp(hers[ceili(a)],a-floorf(a))
		if t>3.285:
			if first:
				phase="mine"
				pointer=Vector2(.44,.555)
				t=.0
			else:lower()
	elif phase!="together" and pressed:
		place(pointer+axis()*Vector2(.378,.782)*dt)
	move(g,dt)

func dot_at(pt,v,age):
	return pt+v*age+Vector3.DOWN*(4.905*age*age)

func move(g,dt):
	var yours=phase in ["ready","mine"]
	var live=phase!="together"
	hand.visible=live and yours
	red.visible=live and not yours
	pen=rect.position+rect.size*pointer
	var light=.0
	if live:
		var arm=hand if yours else red
		var z=.769-.057*absf(.5-pointer.x)+.014*sin(elapsed*2.351)
		var centre=g.eye.project_position(pen,z)
		var twist=(.5-pointer.x)*.564+(.36 if yours else -.411)
		var axes=g.eye.global_basis*Basis(Vector3.FORWARD,-twist)
		if not yours:axes=axes.scaled(Vector3.ONE*.883)
		arm.global_transform=Transform3D(axes,centre)
		coal.global_position=centre+Vector3.UP*.042
		light=.143+.024*sin(elapsed*4.56)
		if dt>.0:
			for j in (2 if g.ui.dim_flash else 3):
				var direction=Vector3(rng.randf_range(-1.,1.),rng.randf_range(-.65,1.),rng.randf_range(-.49,.49)).normalized()
				var velocity=direction*rng.randf_range(.356,1.354)
				sparks.append([centre,velocity,.0,rng.randf_range(.088,.206),pen,pen])
	coal.light_energy=light
	ambient.volume_db=move_toward(ambient.volume_db,(-29. if down else -36.) if live else -67.,dt*38.)
	for i in range(sparks.size()-1,-1,-1):
		var s=sparks[i]
		s[2]+=dt
		if s[2]>s[3]:
			sparks.remove_at(i)
			continue
		s[4]=g.eye.unproject_position(dot_at(s[0],s[1],maxf(.0,s[2]-.013)))
		s[5]=g.eye.unproject_position(dot_at(s[0],s[1],s[2]))

func finish(g,keep):
	cancel_press()
	phase=""
	hand.hide()
	red.hide()
	coal.light_energy=.0
	ambient.stop()
	ambient.queue_free()
	ambient=null
	sparks.clear()
	if keep:
		g.read["yard_glow"]=[first,mine.duplicate()]
		if first:
			g.timeline=["妹妹|哥，下学期咱得换个日历。","远然|这一张才正月。","妹妹|你走的时候写的，礼拜六回来。","远然|嗯。","妹妹|那上头一行一个礼拜六。你让我圈哪个？","远然|我站在窗户底下，把八月份以前的礼拜六，一个一个数给她听。"]
		else:
			g.timeline=["远然|最末尾，她给我挂上一盏歪灯笼。","妹妹|认出来啦。咱家那条路。","远然|早说呀。我就画直点儿。","妹妹|画直了你就进别人家了。","远然|她又用冻红的食指，在黑地里照着走了一趟。"]
	else:
		g.read.erase("yard_spark")
		g.timeline=[]
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	pose.clear()
	g.focusing=false
	g.ui.dot=true
	g.ui.game=null
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func draw(u):
	var x=u.size.x*.5
	var y=u.size.y
	var scale=clampf(y/805.,.73,1.42)
	trace(u,mine,rect,Color("ffcd82"),2.17*scale,1.,true)
	trace(u,hers,rect,Color("ffede1"),1.98*scale,sweep,true)
	for spark in sparks:
		var life=1.-spark[2]/spark[3]
		var tint=Color("eb8438").lerp(GOLD,sqrt(life))
		u.draw_line(spark[4],spark[5],Color(tint,life*.88),1.52*scale,true)
		if life>.28:u.draw_circle(spark[5],1.15*scale,Color(SNOW,life*.87),true,-1,true)
	if phase!="together":
		for j in range(6,0,-1):u.draw_circle(pen,scale*5.25*j,Color(GOLD,.018+.022*(6-j)),true,-1,true)
		for j in 7:
			var angle=TAU*j/7.+.18*sin(j+2.8*elapsed)
			var ray=Vector2.from_angle(angle)*scale
			u.draw_line(pen+ray*2.,pen+ray*(8.+4.*sin(3.53*elapsed+j*5.7)),Color(GOLD,.747),1.22*scale,true)
		u.draw_circle(pen,scale*3.51,SNOW,true,-1,true)
	var text="妹妹    你画一笔，剩下的归我。"
	var guide="拖着画，或按住空格用方向键画    F 先给妹妹    X 放下"
	match phase:
		"hers":
			text="妹妹    矮的那个，是咱们家。" if first else "妹妹    别晃，我接着这头儿。"
			guide="R 再来    X 放下"
		"mine":
			text="妹妹    给我写上哪天放假。" if first else "妹妹    慢点儿，我还在后头呢。"
			guide="拖着画，或按住空格用方向键画    F 写个七    R 重来    X 放下" if mine.is_empty() else ("松手留这一笔    R 重来    X 放下" if down else "E 留这一笔    R 重来    X 放下")
		"together":
			text="妹妹    我这回把日子记牢了。" if first else "妹妹    你看，拐过来就是。"
			guide="E 记住这一回    R 再画一次    X 放下"
	u.draw_texture_rect(u.grad,Rect2(0,y-153.,x*2,154.),false,Color(1.,1.,1.,.91))
	var base=y-minf(y*.051,39.)
	u.press.print_ink(u,text,Vector2(x,base-43.),29 if u.large else 26,SNOW,u.press.hand,1,4,x*1.851)
	u.press.print_ink(u,guide,Vector2(x,base),24 if u.large else 21,MINT,u.press.hand,1,3,x*1.89)
