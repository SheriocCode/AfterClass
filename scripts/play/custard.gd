extends RefCounted
# Work at the actual bowl and crock, with a camera over each. A hand
# can stir at two speeds or make a free circle on the surface. The
# amount of air changes the texture. No timer or failure state.
const Room=preload("res://scripts/world/blue_room.gd")
const O=Room.ORIGIN
const B=Room.POT
const W=Room.PAN
const IVORY=Color("f4e8ce")
const BLUE=Color("b3d4c8")
const RIGHT=Color("edc782")
const OFF=[Vector2(-.611,.124),Vector2(.0,.0),Vector2(.58,-.056)]
const FIRST=["rim","middle","sister"]
const SHRUG=[
	["远然|来，靠边的，能吃出醋来。","陈小满|你别笑，我真没吃过这样的。","远然|你家怎么做？","陈小满|我妈做得可光了，我都能在上头看见自己的鼻子。","陈小满|给我看看你怎么搅的。回去吓她一跳。"],
	["陈小满|怎么把中间的都挖走了？","远然|这块儿嫩。给。","陈小满|我每次都跟我妈说，我不爱吃中间的。","远然|她信了？","陈小满|不信。我俩沿着边上挖，最后当中剩个小岛。","远然|那你今天先把岛吃了吧。"],
	["远然|别动，这勺我有用。","妹妹|我不饿。","远然|那还老扒着门帘？","妹妹|看你俩呢。","陈小满|你过来，咱们把小勺都拿上。你哥等下回。"]]
const DIST=[.134,.241,.217,.147,.193,.234]
const BRASS=[0,2,3]
var room
var pose=[]
var mode=""
var age=.0
var phase=.0
var taking=false
var dragging=false
var spinning=0
var heat=.0
var turn=.0
var beat=.0
var bubbles=.0
var look=1
var cursor=Vector2.ZERO
var previous=Vector2.ZERO
var spots=[]
var centre=Vector2.ZERO
var screen=Vector2.ZERO
var pot=true
var steam=.0
var puff=.0

static func valid(r):
	if r.has("tile_speed") and (not r.tile_speed is int or r.tile_speed<0 or r.tile_speed>2):return false
	if r.has("tile_first") and r.tile_first not in FIRST:return false
	if r.has("tile_coin") and r.tile_coin not in ["gold","white"]:return false
	return r.get("tile_foam",false) is bool and r.get("tile_flour",false) is bool

static func coin(k):
	var a=TAU*(.216+k)/6.
	return W+Vector3(cos(a)*DIST[k],.086,sin(a)*DIST[k])

func begin(g,what):
	room=g.north.land.blue
	pot=what=="stir"
	pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible]
	g.ui.game=self
	g.ui.action=""
	g.ui.date_time=.0
	g.ui.hint_time=.0
	g.ui.dot=false
	g.girl.hide()
	cancel_press()
	age=.0
	phase=.0
	heat=.0
	turn=.0
	beat=.0
	bubbles=.0
	steam=.0
	puff=.0
	if pot:
		mode="mix"
		look=1
		room.set_food(false)
		room.parts.Steamer.hide()
		room.parts.WhiskPair.show()
		g.hold_view(O+B+Vector3(.016,.708-1.58,.283),O+B+Vector3(0.,.068,.0),35.)
		g.snd.fx("tinlid",-13.,.833)
		whisk()
	else:
		mode="water"
		look=0
		g.hold_view(O+W+Vector3(.0,1.587-1.58,.068),O+W+Vector3(0.,.493,.0),53.)
	project(g)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func project(g):
	screen=g.ui.size
	spots=[]
	if pot:
		centre=g.eye.unproject_position(O+B+Vector3.UP*.075)
		for p in OFF:spots.append(g.eye.unproject_position(O+B+Vector3(.13*p.x,.108,.13*p.y)))
	else:
		centre=g.eye.unproject_position(O+W+Vector3.UP*.613)
		for j in 6:spots.append(g.eye.unproject_position(O+coin(j)))
	cursor=spots[look]

func cancel_press():
	taking=false
	dragging=false
	spinning=0

func finish(g,keep):
	if keep:
		if pot:
			g.read["tile_first"]=FIRST[look]
			g.read["tile_foam"]=bubbles>=.483
			g.timeline=SHRUG[look].duplicate()+g.timeline
			if bubbles>=.483:g.timeline.push_front("陈小满|半碗涨成一大碗。醋呢？我往小孔里头点。")
			else:g.timeline.push_front("奶奶|这小子还学会轻轻打了。碗边上一圈儿小眼儿。")
		else:
			g.read["tile_coin"]="gold" if look in BRASS else "white"
			var notes=["陈小满|黄的。五毛？","远然|我奶奶每回倒缸，在底下又给我添一个。","陈小满|怎么不捞？","远然|小时候够不着。后来蹲小板凳上够着了，我妹就跟我商量。","远然|再等等。明年换缸，说不定还能多一个。"]
			if look not in BRASS:notes=["陈小满|白的。你奶奶也拿这个压缸？","远然|不是。我有一阵想逃学，去镇上找我爸。车票钱没攒够，藏这儿了。","陈小满|要找他干吗？","远然|他答应带我坐第一趟车。天不亮就走了。","陈小满|你还坐不坐？","远然|明天够早的话。","陈小满|那你别藏这儿，上车以后再给他看。"]
			g.timeline=notes+g.timeline
	else:g.read.erase("tile_bowl" if pot else "tile_crock")
	room.reset(g)
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.girl.visible=pose[3]
	g.focusing=false
	g.ui.dot=true
	g.ui.game=null
	mode=""
	pose.clear()
	cancel_press()
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func whisk():
	var pair=room.parts.WhiskPair
	pair.position=B+Vector3(.082*cos(turn),.033,.077*sin(turn))
	pair.rotation=Vector3(.511+.11*cos(turn),-.42+.13*sin(turn),-.364-.13*cos(turn))
	room.cooker.set_shader_parameter("mixed",smoothstep(.0,13.,heat))
	room.cooker.set_shader_parameter("stir",turn*.511)

func lid(g):
	if mode!="mix":return
	mode="cover"
	cancel_press()
	phase=.0
	room.parts.WhiskPair.hide()
	room.cooker.set_shader_parameter("mixed",1.)
	room.cooker.set_shader_parameter("foam",clampf(.179+bubbles*.79,.179,1.))
	room.parts.Steamer.show()
	room.parts.Steamer.position=B+Vector3(-.391,.422,.0)
	room.parts.Steamer.rotation.z=-.626
	g.snd.fx("tinlid",-13.,.774)

func stir(g,dist,brisk):
	heat+=absf(dist)
	turn+=dist
	beat+=absf(dist)
	if brisk:bubbles=minf(1.,bubbles+absf(dist)*.076)
	if beat>PI:
		beat=fmod(beat,PI)
		g.snd.fx("stiregg",-11.,1.237 if brisk else .857)
	whisk()
	if heat>=TAU*3.:lid(g)

func hand(g,k):
	if look==k:return
	look=k
	cursor=spots[k]
	if mode=="water" and puff>.0:puff=.0

func near(g,p):
	var nearest=look
	for j in spots.size():
		if p.distance_to(spots[j])<p.distance_to(spots[nearest]):nearest=j
	if p.distance_to(spots[nearest])>.113*screen.y:return false
	hand(g,nearest)
	return true

func open(g):
	mode="open"
	phase=.0
	g.snd.fx("tinlid",-16.,1.211)

func input(g,e,key,click):
	if key==KEY_X:
		finish(g,false)
		return
	var ok=key in [KEY_E,KEY_ENTER,KEY_SPACE]
	if e is InputEventKey and not e.pressed:
		if e.keycode in [KEY_D,KEY_A,KEY_LEFT,KEY_RIGHT]:spinning=0
		if e.keycode in [KEY_E,KEY_ENTER,KEY_SPACE]:taking=false
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
		dragging=false
		taking=false
	var left=key in [KEY_LEFT,KEY_A,KEY_UP]
	var right=key in [KEY_RIGHT,KEY_D,KEY_DOWN]
	if mode=="mix":
		if key==KEY_F:
			if heat<.01:bubbles=.73
			lid(g)
			return
		if ok:taking=true
		if click:
			dragging=true
			previous=e.position-centre
		if left or right:spinning=-1 if left else 1
		if e is InputEventMouseMotion and dragging:
			var delta=e.position-centre
			if minf(previous.length(),delta.length())>screen.y*.025:
				var push=clampf(previous.angle_to(delta),-.738,.738)
				stir(g,push,absf(push)>.098)
			previous=delta
		return
	if mode=="cover":
		if key==KEY_F:phase=maxf(phase,2.611)
		if (ok or click) and phase>=2.129:open(g)
		return
	if mode in ["water","choose"]:
		if left or right:hand(g,posmod(look+(1 if right else -1),spots.size()))
		if click or e is InputEventMouseMotion:
			if not near(g,e.position) and click:return
		if mode=="water":
			if (click or ok) and not taking:
				taking=true
				g.snd.fx("crockdrop",-14.,1.173 if look in BRASS else .837)
			if key==KEY_F:puff=1.
		elif ok or click or key==KEY_F:
			mode="scoop"
			phase=.0
			g.snd.fx("stiregg",-18.,.684)

func step(g,dt):
	age+=dt
	phase+=dt
	if screen!=g.ui.size:project(g)
	room.cooker.set_shader_parameter("travel",age)
	room.tube.set_shader_parameter("travel",age)
	match mode:
		"water","reveal":
			if mode=="reveal" and phase>1.053:
				finish(g,true)
				return
			if mode=="water" and puff<1.:puff=clampf(puff+dt*(1.261 if taking else -.626),.0,1.)
			# Intersect the line of sight to the coin with the water plane.
			# Using the projected floor directly makes the ripple miss by parallax.
			var eye=g.eye.global_position-O
			var at=coin(look)
			var cross=at.lerp(eye,(W.y+.613-at.y)/(eye.y-at.y))-W
			room.tube.set_shader_parameter("centre",Vector2(cross.x,cross.z)/.387)
			room.tube.set_shader_parameter("blow",puff)
			if mode=="water" and puff>=1.:
				mode="reveal"
				phase=.0
				cancel_press()
				g.snd.fx("crockdrop",-14.,.73)
		"mix":
			if spinning!=0:stir(g,dt*15.84*spinning,true)
			elif taking:stir(g,dt*7.07,false)
		"cover","open":
			var s=smoothstep(.0,.511,phase)
			var down=1.-s if mode=="open" else s
			var lid_part=room.parts.Steamer
			var arrive=mode=="cover"
			var jiggle=absf(sin(phase*20.))*smoothstep(.943,2.116,phase)*.0061 if arrive else .0
			lid_part.position=B+Vector3((-.362 if arrive else .416)*(1.-down),.051+jiggle+.327*(1.-down),-.019*(1.-down))
			lid_part.rotation.z=(1.-down)*(-.615 if arrive else .804)
			steam=smoothstep(.526,2.118,phase) if arrive else 1.
			room.cooker.set_shader_parameter("cooked",steam)
			room.froth.position=B+Vector3.UP*lerpf(.061,.102,steam)
			room.froth.scale=Vector3.ONE*(1.+.05*steam)
			if arrive and phase>=3.67:open(g)
			elif not arrive and s>=1.:
				lid_part.hide()
				mode="choose"
				room.parts.GrannySpoon.show()
				phase=.0
				project(g)
		"choose","scoop":
			var xy=OFF[look]
			var t=phase if mode=="scoop" else .0
			var dip=smoothstep(.0,.233,t)
			var rise=smoothstep(.24,.963,t)
			var spoon=room.parts.GrannySpoon
			var food=room.parts.Spoonful
			spoon.position=B+Vector3(.13*xy.x-.047*rise,.163-.073*dip+.182*rise,.13*xy.y+.048*rise)
			spoon.rotation=Vector3(.0,-.36*(look-1),-.093)
			food.transform=spoon.transform
			food.visible=t>.226
			room.cooker.set_shader_parameter("spoon_xy",xy)
			room.cooker.set_shader_parameter("scooped",dip)
			if t>=1.124:finish(g,true)

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var y=u.size.y
	var base=y-minf(y*.054,38.)
	var line=""
	var keys=""
	match mode:
		"mix":
			line="远然    再搅几圈就能上锅。" if heat>8. else "奶奶    筷子搅得急，出来的眼儿就多。"
			keys="拖着筷子画圈    按住 E 慢搅    按住 ← → 快搅    F 帮忙盖锅    X 放下"
			u.draw_arc(centre,y*.235,1.172,1.969,24,Color(BLUE,.536),1.911,true)
			u.draw_arc(centre,y*.235,1.172,1.172+.797*heat/(TAU*3.),24,RIGHT,3.814,true)
		"cover","open":
			line="远然    到蓝线这儿了。" if steam>.952 else "远然    听着，锅盖快跳起来了。"
			if mode=="cover" and phase>=2.129:keys="E 揭盖"
		"choose","scoop":
			line=["碗边孔多。往孔里点几滴醋，给小满。","把中间最嫩的一勺给小满。","先给扒着门帘的妹妹舀一勺。"][look]
			if mode=="choose":
				keys="点碗里    ← → 挪勺子    E 舀起    X 放下"
				for j in 3:
					var p=spots[j]+Vector2(.0,y*.129)
					u.draw_arc(p,16.,.628,2.475,19,RIGHT if j==look else Color(BLUE,.61),3. if j==look else 1.7,true)
		"water","reveal":
			line=["远然    是黄的。","远然    白的，边上有道划痕。"][0 if look in BRASS else 1] if puff>.461 else "陈小满    哎，别拿手捞，水要浑了。"
			if mode=="water":
				keys="移动鼠标或 ← → 找钢镚儿    按住左键或 E 吹气    F 一起吹    X 起身"
				u.draw_arc(cursor,23.,.792,2.362,20,RIGHT,2.16,true)
				if puff>.0:u.draw_arc(cursor,23.+puff*11.,.792,.792+puff*4.83,41,BLUE,2.47,true)
	u.draw_texture_rect(u.grad,Rect2(0,y-157.,x*2,158.),false,Color(1.,1.,1.,.916))
	d.print_ink(u,line,Vector2(x,base-43.),28 if u.large else 25,IVORY,d.hand,1,4,x*1.828)
	if keys!="":d.print_ink(u,keys,Vector2(x,base),23 if u.large else 21,BLUE,d.hand,1,3,x*1.883)
