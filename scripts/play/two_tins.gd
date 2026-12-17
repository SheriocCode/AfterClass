extends "res://scripts/play/bakery_act.gd"
# Two tins share the same furnace. Time only passes while we deliberately
# wait. Turning a tray transfers the hot ends to the cooler side. Taking it
# out keeps that batch pale while the other takes colour.
const AT=Vector3(-1.175,1.568,-3.084)
const SEE=Vector3(-1.184,1.11,-5.026)
const MINIMUM=304
const PULL_TIME=.384
const TURN_TIME=1.176
const CORNERS=[.941,1.126,1.058]
const KEYS=[KEY_SPACE,KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_R,KEY_F,KEY_E,KEY_X]
const ACTIONS=["按住空格等火候","↑ 上盘","↓ 下盘","← 拉出来","→ 推回去","R 转盘","F 小满来","E 出炉","X 搁下"]
const CENTERS=[.121,.262,.342,.438,.548,.647,.735,.825,.907]
var chosen=1
var spin=[0,0]
var draw_out=[false,false]
var distance=[.0,.0]
var current=-1
var rotating=.0
var heating=false
var dragging=-1
var shift=.0
var call=""
var quiet=.0
var heat_sfx=.0

static func palette_valid(tint,baked):
	if not tint is Array or tint.size()!=24:return false
	for n in tint:
		if not n is int or n<(MINIMUM if baked else 100) or n>1000:return false
	return true

static func valid(r):
	if r.has("batch_gold") and (r.has("batch_oven") or not palette_valid(r.batch_gold,true)):return false
	if not r.has("batch_oven"):return true
	var tin=r.batch_oven
	if not tin is Dictionary or not palette_valid(tin.get("tint",[]),false):return false
	for part in ["spin","draw"]:
		if not tin.get(part,[]) is Array or tin.get(part,[]).size()!=2:return false
		for n in tin[part]:
			if part=="spin" and (not n is int or n not in [0,1]):return false
			if part=="draw" and not n is bool:return false
	return true

static func result(gold):
	if gold.is_empty():return ""
	if gold.min()>=537:return "dark"
	if gold.max()<648:return "light"
	return "both"

static func row_grade(gold,i):
	var edge=gold.slice(12*i,12*(i+1))
	return edge.max()

func begin(g):
	open(g,AT,SEE,45.)
	var draft=g.read.get("batch_oven",{})
	spin=draft.get("spin",[0,0]).duplicate()
	draw_out=draft.get("draw",[false,false]).duplicate()
	distance=[float(int(draw_out[0])),float(int(draw_out[1]))]
	current=-1
	rotating=.0
	heating=false
	heat_sfx=.0
	dragging=-1
	chosen=1
	shift=.0
	call=""
	quiet=.0
	site.reset_tins(g.read)
	pose(.0)

func cancel_press():
	super()
	heating=false
	dragging=-1

func tint():
	var a=[]
	for v in site.heat:
		a.append(clampi(roundi(v.x*1000.),100,1000))
		a.append(clampi(roundi(v.y*1000.),100,1000))
	return a

func finish(g,take):
	var grade=tint()
	if take:
		g.read.erase("batch_oven")
		g.read["batch_gold"]=grade
		g.read["batch_turn"]=true
		g.snd.fx("rack",-13.,.814)
	else:
		g.read.erase("batch_turn")
		# A turn interrupted halfway settles to the nearer orientation.
		if current>=0 and rotating>.5:spin[current]=1-spin[current]
		g.read["batch_oven"]={"tint":grade,"spin":spin.duplicate(),"draw":draw_out.duplicate()}
	site.reset_tins(g.read)
	close(g,"batch_baked" if take else "")

func change(g,row,value):
	if draw_out[row]==value:return
	draw_out[row]=value
	g.snd.fx("rack",-17.,1. if value else .823)

func turn(g,row):
	if current>=0:return
	chosen=row
	heating=false
	dragging=-1
	current=row
	rotating=.0
	g.snd.fx("rack",-16.,1.156)

func lift(g):
	if current>=0:return
	if tint().min()<MINIMUM:
		if draw_out[0] or draw_out[1]:call="有一盘还在外头。推回去，再等一等。"
		else:call="心儿还软。咱俩背一遍课文，再拉开看看。"
		quiet=2.6
		return
	heating=false
	change(g,0,true)
	change(g,1,true)
	completing=.001

func row_at(pos):
	var nearest=-1
	var best=INF
	for row in 2:
		var q=eye.unproject_position(site.parts["Rack"+str(row)].global_position)
		var d=absf(q.y-pos.y)
		if d<best:
			best=d
			nearest=row
	return nearest

func button(pos,size):
	if pos.y<size.y-62. or pos.x<size.x*.042 or pos.x>size.x*.956:return -1
	for j in KEYS.size()-1:
		if pos.x<size.x*(CENTERS[j]+CENTERS[j+1])*.5:return j
	return KEYS.size()-1

func input(g,e,k,click):
	if click:
		var i=button(e.position,g.ui.size)
		if i>=0:
			k=KEYS[i]
			click=false
		elif e.position.y>g.ui.size.y-106.:return
	if stop(e,k):
		finish(g,completing>.0)
		return
	if completing>.0:return
	if e is InputEventKey and not e.pressed and e.keycode==KEY_SPACE:heating=false
	if e is InputEventMouseButton and not e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		if dragging>=0:
			if absf(e.position.y-shift)<10.:change(g,dragging,not draw_out[dragging])
			else:change(g,dragging,e.position.y>shift)
		dragging=-1
		heating=false
		return
	if k==KEY_F:
		heating=false
		assisting=not assisting
		if assisting:
			change(g,0,false)
			change(g,1,false)
		return
	if k in [KEY_UP,KEY_W,KEY_1,KEY_DOWN,KEY_S,KEY_2]:
		assisting=false
		chosen=1 if k in [KEY_UP,KEY_W,KEY_1] else 0
	if current>=0:return
	if click:
		assisting=false
		chosen=row_at(e.position)
		if e.double_click:turn(g,chosen)
		else:
			shift=e.position.y
			dragging=chosen
	elif e is InputEventMouseMotion and dragging>=0 and absf(e.position.y-shift)>10.:
		change(g,dragging,e.position.y>shift)
	elif k==KEY_SPACE:
		assisting=false
		heating=true
	elif k in [KEY_E,KEY_ENTER]:lift(g)
	elif k==KEY_R:
		assisting=false
		turn(g,chosen)
	elif k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		assisting=false
		change(g,chosen,k in [KEY_LEFT,KEY_A])

func roast(dt):
	for index in 12:
		var row=1 if index>5 else 0
		if current==row or draw_out[row]:continue
		var front=index%6>=3
		var toward=spin[row]==0
		var factor=(.096 if row==1 else .071)*CORNERS[index%3]*dt
		var burn=Vector2(1.63,1.21) if front!=toward else Vector2(1.,.71)
		if not toward:burn=Vector2(burn.y,burn.x)
		var cake=site.heat[index]
		cake+=factor*burn*Vector2(1.22-.594*cake.x,1.22-.594*cake.y)
		site.heat[index]=cake.min(Vector2.ONE)

func pose(dt):
	for j in 2:
		var turn_angle=spin[j]*PI
		var out=1. if draw_out[j] else .0
		if j==current:
			turn_angle+=PI*smoothstep(.29,.715,rotating)
			out=maxf(out,smoothstep(.0,.288,rotating)*(1.-smoothstep(.719,1.,rotating)))
			distance[j]=out
		else:distance[j]=move_toward(distance[j],out,dt/PULL_TIME)
		site.put_tin(j,distance[j],turn_angle)

func step(g,dt):
	age+=dt
	quiet=maxf(.0,quiet-dt)
	if current>=0:
		rotating+=dt/TURN_TIME
		if rotating>=1.:
			spin[current]=1-spin[current]
			current=-1
			g.snd.fx("rack",-19.,.872)
	if completing>.0:
		completing+=dt
		if completing>.879:
			finish(g,true)
			return
	elif (heating or assisting) and current<0:
		roast(dt)
		heat_sfx-=dt
		if heat_sfx<=.0:
			g.snd.fx("fluted",-26.,.715)
			heat_sfx=1.212
		if assisting:
			var palette=tint()
			if row_grade(palette,0)>=548 and palette.slice(0,12).min()>=MINIMUM and not draw_out[0]:change(g,0,true)
			if row_grade(palette,1)>=823 and palette.slice(12).min()>=MINIMUM and not draw_out[1]:change(g,1,true)
			if draw_out[0] and draw_out[1]:lift(g)
	pose(dt)

func draw(u):
	var palette=tint()
	var ready=palette.min()>=MINIMUM
	if completing>.0:
		words(u,"出炉啦。","")
		return
	for j in 2:
		var rack=site.parts["Rack"+str(j)]
		var pos=eye.unproject_position(rack.global_position)
		var high=row_grade(palette,j)
		var desc="还白着" if high<371 else ("有点黄" if high<534 else ("正金黄" if high<684 else "糊边了"))
		if draw_out[j]:desc="晾一晾"
		if current==j:desc="调个头"
		var x=u.size.x*.145
		var lit=Color("ffde9b") if j==chosen else Color("f3ead7")
		u.press.print_ink(u,desc,Vector2(x,pos.y+8.),22 if u.large else 20,lit,u.press.hand,1,3,u.size.x*.192)
		if j==chosen:arrow(u,Vector2(x+u.size.x*.079+sin(age*4.)*2.,pos.y),Vector2.RIGHT,lit)
	var label="小满想要糊边，给她妈留几块软的。"
	if ready:label="都熟了。想等一盘糊边，先把另一盘拉出来。"
	if draw_out[0] and draw_out[1]:label="哪盘还得烤，选好再推回去。"
	if quiet>.0:label=call
	if assisting:label="你帮我听着车响。我看火。"
	if current>=0:label="里头火大，把里外倒个个儿。"
	words(u,label,"")
	var tip=button(u.get_local_mouse_position(),u.size)
	for i in ACTIONS.size():
		var active=tip==i or i==0 and heating or i==6 and assisting or i==5 and current!=-1
		var hue=Color("ffda91") if active else Color("ebebdc")
		var x=CENTERS[i]*u.size.x
		var y=u.size.y-36.
		var size=[.151,.072,.072,.101,.101,.076,.09,.071,.072][i]
		var desc="F 我来" if i==6 and assisting else ACTIONS[i]
		u.press.print_ink(u,desc,Vector2(x,y),21 if u.large else 19,hue,u.press.hand,1,3,u.size.x*size)
		if active:
			u.draw_polyline(PackedVector2Array([Vector2(x-17.,y+9.),Vector2(x+3.,y+7.),Vector2(x+27.,y+8.)]),hue,1.36,true)
