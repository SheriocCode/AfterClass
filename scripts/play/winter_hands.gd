extends RefCounted
# The marks that survive X are the visible ones. Hands go back in pockets
# on pause. No test of reflexes is needed to get the call on the landline.
const Court=preload("res://scripts/world/snow_court.gd")
const P=Court.P
const INK=Color("f9ead0")
const HONEY=Color("efc887")
const GREY=Color("c5dad3")
const FOOD=["土豆","豆腐","白菜","白肉"]
const SEATS=["爷爷的蓝边碗","妹妹的豁口碗","奶奶那只绿的"]
var fight=preload("res://scripts/play/snow_fight.gd").new()
var mode=""
var court
var pose=[]
var hold=false
var elapsed=.0
var aim=0
var note=""
var ttl=.0
var clock=.0
var step_at=0
var length=.0
var last=Vector2.ZERO
var lit=false
var start=.0
var ashes=.0
var swing=.0
var serving=[]
var reach=[]
var handoff=.0
var mouth
var dabbed=false
var frozen=false
var bowl_at
var tip

const MAXIMUM={"yard_rows":3,"yard_pastes":3,"yard_roll":10,"yard_hits":6,"yard_wet":6}

static func valid(r):
	for k in MAXIMUM:
		var n=r.get(k,0)
		if not n is int or n<0 or n>MAXIMUM[k]:return false
	if r.has("yard_hat") and (r.yard_hat not in ["knit","pail"] or r.get("yard_roll",0)!=10):return false
	if r.has("yard_word") and (r.yard_word not in ["peace","family"] or r.get("yard_pastes",0)!=3):return false
	if r.has("yard_hits")!=r.has("yard_wet"):return false
	var dinner=r.get("yard_bowls",[])
	if not dinner is Array or dinner.size()>3 or not dinner.all(func(n):return n is int and n>=0 and n<4):return false
	return r.get("yard_hush",false) is bool

func look(g,at,target,degrees):
	g.hold_view(P+at-Vector3.UP*1.58,P+target,degrees)

func begin(g,id):
	mode=id
	court=g.yard.land
	pose=[g.player.transform,g.eye.transform,g.eye.fov]
	g.ui.game=self
	g.ui.action=""
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.dot=false
	hold=false
	elapsed=.0
	ttl=.0
	clock=.0
	length=.0
	aim=0
	frozen=false
	lit=false
	dabbed=false
	handoff=.0
	serving=[]
	reach=[]
	match id:
		"toss":fight.start(g,court)
		"man":
			step_at=g.read.get("yard_roll",0)
			look(g,Vector3(-.627,1.163,-5.477),Court.MAN+Vector3.UP*.729,50.)
			aim=1 if g.read.has("yard_hits") else 0
			court.snow_height(step_at)
			if step_at==10:dress()
		"paste":
			step_at=g.read.get("yard_pastes",0)
			if step_at<3:dip(g)
			else:look(g,Vector3(-4.109,1.568,-6.341),Court.GATE,63.7)
		"build":
			step_at=mini(2,g.read.get("yard_rows",0))
			look(g,Vector3(.856,1.614,-7.863),Court.OVEN+Vector3.UP*.645,46.)
			court.parts.CoalBlock.show()
			court.coals(step_at)
			pick(g)
		"serve":
			look(g,Vector3(-5.357,2.241,-4.041),Vector3(-5.253,.931,-3.413),48.)
			serving=g.read.get("yard_bowls",[]).duplicate()
			aim=3
			arrange(g)
		_:assert(false,"Unknown winter activity "+id)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func cancel_press():
	hold=false
	last=Vector2.ZERO

func say(words,interval=1.53):
	note=words
	ttl=interval

func input(g,e,key,click):
	if key==KEY_X:
		finish(g,false)
		return
	if (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed) or (e is InputEventKey and e.keycode in [KEY_E,KEY_SPACE,KEY_ENTER] and not e.pressed):hold=false
	var ok=key in [KEY_ENTER,KEY_SPACE,KEY_E]
	var left=key in [KEY_LEFT,KEY_A,KEY_UP,KEY_W]
	var right=key in [KEY_RIGHT,KEY_D,KEY_DOWN,KEY_S]
	var pointer=click or e is InputEventMouseMotion
	var p=e.position if pointer else Vector2.ZERO
	var side=int(right)-int(left)
	if ok or click:
		hold=true
		if click:last=p
	match mode:
		"toss":
			if fight.input(g,e,key,click):finish(g,true)
		"man":
			if step_at==10:
				if side:aim=posmod(aim+side,2)
				if pointer:aim=int(p.x>=g.ui.size.x*.5)
				dress()
				if ok or click or key==KEY_F:finish(g,true)
			elif key==KEY_F:
				step_at=10
				court.snow_height(10)
				dress()
				hold=false
				say("妹妹    我按着，你把脑袋安上。")
			elif ok or click or side:roll(g,.616)
			elif hold and pointer:
				roll(g,minf(.954,p.distance_to(last)/g.ui.size.y*5.))
				last=p
		"paste":
			if step_at==3:
				if side:aim=posmod(aim+side,2)
				if pointer:aim=int(p.x>=g.ui.size.x*.5)
				court.verses(3,"peace" if aim==0 else "family")
				if ok or click or key==KEY_F:finish(g,true)
			elif key==KEY_F:
				step_at=3
				court.verses(3,"peace")
				court.brush.hide()
				say("奶奶    手往下点。盖住旧的。")
				hold=false
			elif lit:
				if click or ok:press(g)
			elif ok or click or side:
				if not dabbed:wet(g)
				else:spread(g,.186)
			elif hold and pointer and dabbed:
				var diff=p-last
				var forward=-diff.x if step_at==2 else diff.y
				if step_at==2:forward=absf(forward)
				spread(g,clampf(forward/g.ui.size.y*1.78,.0,.226))
				last=p
		"build":
			if frozen:
				if click or ok or key==KEY_F:finish(g,true)
			elif key==KEY_F:
				step_at=3
				stack(g)
			elif click or ok:
				if absf(ashes)<.226:stack(g)
				else:
					say("父亲    偏了。搁上一圈的正当间。")
					g.snd.fx("knock",-21.,.65)
					clock=.0
		"serve":
			if handoff>.0:return
			if serving.size()==3:
				if ok or click or key==KEY_F:finish(g,true)
				return
			if side and not lit:
				aim=posmod(aim+side,4)
				point(g)
			if key==KEY_F:
				aim=[1,0,2][serving.size()]
				ladle(g)
			elif lit:
				if click or ok:
					ladle(g)
			elif ok or click:
				if click:choose(p)
				scoop(g)
			elif pointer:
				choose(p)
				point(g)

func roll(g,distance):
	if step_at>=10:return
	length+=distance
	if length>=1.:
		length-=1.
		step_at+=1
		g.snd.fx("paper",-18.,.841+.026*step_at)
		if step_at==6:
			court.parts.SnowBody.position.x=Court.MAN.x
			say("妹妹    留一点干净的，我要给它洗脸。")
		if step_at==10:
			ttl=.0
			length=.0
			hold=false
			dress()
	court.snow_height(step_at+length)

func dress():court.cap("pail" if aim==0 else "knit")

func dip(g):
	court.brush.show()
	dabbed=false
	lit=false
	length=.0
	ttl=.0
	hold=false
	look(g,Vector3(-5.783,1.493,-7.719),Court.BRUSH+Vector3.UP*.163,47.)
	court.brush.position=Court.BRUSH
	court.brush.rotation=Vector3(.352,.0,-.262)

func wet(g):
	dabbed=true
	g.snd.fx("paste",-11.,.861+.094*step_at)
	look(g,Vector3(-4.111,1.563,-6.341),Court.GATE,63.7)
	spread(g,.012)

func spread(g,amount):
	if lit:return
	length=minf(1.,length+amount)
	var paper=court.parts["Rice"+str(step_at)]
	var org=court.initial[paper.name].origin
	paper.show()
	var across=step_at==2
	var path=Vector3(1.296,.0,.0) if across else Vector3(.0,1.808,.0)
	paper.scale=Vector3(length,1.,1.) if across else Vector3(1.,length,1.)
	paper.position=org+path*(1.-length)*.5
	court.brush.position=org+path*(.5-length)+Vector3(.0,.0,.032)
	court.brush.rotation=Vector3(1.293+.157*sin(length*8.),-.198 if across else .084,.0)
	if length>=1.:
		lit=true
		hold=false
		g.snd.fx("paste",-15.,1.419)
		court.brush.hide()

func press(g):
	g.snd.fx("paper",-11.,.993)
	step_at+=1
	court.verses(step_at,"peace")
	if step_at==3:
		hold=false
		ttl=.0
		aim=0
	else:dip(g)

func pick(g):
	clock=.0
	ashes=.544
	start=[.419,.974,1.328][step_at]
	court.parts.CoalBlock.position=Court.OVEN+Vector3(ashes,start,-.194)
	swing=1.841+step_at*.319 if g.bob else 1.151

func stack(g):
	g.snd.fx("knock",-16.,.723+step_at*.117)
	step_at=mini(3,step_at+1)
	court.coals(step_at)
	if step_at==3:
		frozen=true
		court.parts.CoalBlock.hide()
		look(g,Vector3(1.704,1.481,-4.023),Court.OVEN+Vector3(0,1.203,.239),49.)
		ttl=.0
	else:
		pick(g)
		say("父亲    这一圈再往里收一点。" if step_at==1 else "父亲    尖尖朝上。",1.112)

func arrange(g):
	# Fan the real pieces of food onto the sloping sides of the pot.
	# Point directly at what is floating there, then carry it into a bowl.
	reach=[]
	for j in 4:
		var piece=court.parts[Court.LAYERS[j]]
		piece.scale=Vector3(.547,.792,.547)
		piece.position=Court.PAN+Vector3(.126*(1-2*(j%2)),.062+.006*j,.123*(1-2*(j/2)))
		reach.append(g.eye.unproject_position(P+piece.position))
	point(g)

func choose(p):
	for j in 4:
		if reach[j].distance_to(p)<reach[aim].distance_to(p):aim=j

func point(g):
	court.ladle.rotation.y=2.951
	court.ladle.position=court.parts[Court.LAYERS[aim]].position+Vector3(.0,.032,-.046)
	tip=g.eye.unproject_position(P+court.ladle.position)
	mouth=g.eye.unproject_position(P+Court.BOWLS[mini(2,serving.size())])

func scoop(g):
	lit=true
	court.ladle.position.y+=.065
	g.snd.fx("paste",-17.,.761)

func ladle(g):
	lit=false
	handoff=.68
	bowl_at=Court.BOWLS[serving.size()]
	start=court.ladle.position
	court.dish[serving.size()].mesh=court.parts[Court.LAYERS[aim]].mesh
	court.dish[serving.size()].show()
	g.snd.fx("paddle",-23.,1.165)

func drop(g):
	g.snd.fx("key",-19.,.727)
	serving.append(aim)
	court.ladle.position=start+Vector3.UP*.067
	court.ladle.rotation.z=.0
	if serving.size()<3:
		say(["爷爷    我这口牙可省了，抿一下就行了。","爷爷    给我正好。我爱吃那个眼儿里灌进去的汤。","爷爷    这还是咱们地里的。","爷爷    哎，你奶奶说我只能吃一片。"][aim] if serving.size()==1 else ("妹妹    圆的留着，最后吃。" if aim==0 else "妹妹    帮我扣个碗。手套还没脱下来。"),1.94)
		aim=3
		point(g)
	else:
		ttl=.0
		court.ladle.transform=court.initial.EveLadle
		court.ladle.rotation.y=2.438

func step(g,dt):
	elapsed+=dt
	ttl=maxf(.0,ttl-dt)
	clock+=dt
	match mode:
		"man":
			if hold and step_at<10:roll(g,dt*2.653)
			if step_at<6:
				court.parts.SnowBody.rotation.x=-.965*(step_at+length)
				court.parts.SnowBody.position.x=Court.MAN.x+sin((step_at+length)*PI/3.)*.321
			elif step_at<10:court.parts.SnowHead.rotation.z=.913*(step_at+length)
		"toss":fight.step(g,dt)
		"paste":
			if step_at<3 and not lit and dabbed and hold:spread(g,dt*.718)
		"build":
			if not frozen:
				ashes=.544*cos(clock*swing)
				court.parts.CoalBlock.position.x=Court.OVEN.x+ashes
				court.parts.CoalBlock.position.y=start+.049*absf(ashes)
				court.parts.CoalBlock.rotation.y=ashes*.33
		"serve":
			if handoff>.0:
				handoff=maxf(.0,handoff-dt)
				var t=smoothstep(.0,.68,.68-handoff)
				var hand=start.lerp(bowl_at,t)+Vector3.UP*(.224*sin(t*PI)+.048*t)
				court.ladle.position=hand
				court.ladle.rotation.z=.959*t
				court.dish[serving.size()].position=hand-Vector3.UP*.048
				if handoff==.0:drop(g)
			elif lit:
				court.ladle.position.y=1.135+.012*sin(elapsed*3.079)

func finish(g,done):
	var r=g.read
	var ret=[]
	match mode:
		"toss":
			if done or fight.throws>0:
				r["yard_hits"]=fight.mine
				r["yard_wet"]=fight.hers
				if fight.mine>fight.hers:ret=["妹妹|再来。刚才那个，毛线帽子顶上的球不算。","远然|咱可说好了的，帽子归我半天。","妹妹|那你拿去。里头还有一把雪。"]
				elif fight.hers>0:ret=["远然|蹲下去掸了半天。","妹妹|哥，别掸了。","远然|她一扯我帽子，又出来半个雪球。"]
				else:ret=["妹妹|来，手伸过来。","远然|她把攥好的那一团放我手里，一点一点掰开。里头裹着颗冻梨。"]
			if not done:r.erase("yard_play")
		"man":
			r["yard_roll"]=step_at
			if done:
				r["yard_hat"]="knit" if aim else "pail"
				if aim:ret=["妹妹|你给它戴我的？","远然|明天早起就给你拿回来。","妹妹|你把边儿翻上去，它听不见。"]
				else:ret=["妹妹|那个桶漏。","远然|给它接着。","妹妹|明天它要是长高了，就能喝着自己的水了。"]
			else:r.erase("yard_man")
		"paste":
			r["yard_pastes"]=step_at
			if done:
				r["yard_word"]="family" if aim else "peace"
				if aim:ret=["奶奶|阖家欢乐。这回你认识头一个字了。","远然|小时候我一直念开。","奶奶|你姑回来就喊开门，谁说你念错了。"]
				else:ret=["奶奶|出入平安。你去外头念一遍。","远然|门从里头别上了！","奶奶|敲门哪。","远然|我一敲，屋里有人答应。","奶奶|这才算一进一出。"]
			else:r.erase("yard_gate")
		"build":
			r["yard_rows"]=step_at
			if done:
				ret=["父亲|上头压一块尖的。","远然|爸，底下那张纸湿了。","父亲|你再摸摸口袋。","远然|我爸把自己的工资条对折再对折，塞在煤缝里。","父亲|你奶奶老得找你要张卷子。今儿算我的。"]
			else:r.erase("yard_coal")
		"serve":
			r["yard_bowls"]=serving.duplicate()
			if done:
				ret=["奶奶|你没给你自己盛？","远然|这儿还有一碗。"]
				if serving[2]==1:ret+=["奶奶|来。把勺子伸出来。","远然|奶奶把碗挪低，又给我滗了半碗豆腐汤。"]
				elif serving[2]==3:ret+=["奶奶|你也吃。","远然|最后那片肉，在我们俩碗里来回走了三趟。"]
				else:ret+=["奶奶|你姑小时候一见这个，就把饭往菜里倒。","远然|我也是。","奶奶|我没说不好。给你拿个大点儿的碗。"]
			else:r.erase("yard_stew")
	court.reset(r)
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.focusing=false
	g.ui.dot=true
	g.ui.game=null
	g.timeline=ret+g.timeline
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	mode=""
	g.advance()

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var y=u.size.y
	var h=y-minf(y*.051,39.)
	var line=""
	var keys=""
	match mode:
		"man":
			line="妹妹    那头没踩过，往那边滚。" if step_at<6 else "妹妹    脑袋小点，安稳。"
			keys="按住空格或拖一拖滚雪    F 妹妹来帮忙    X 先放下"
			if step_at==10:
				line="妹妹    小铁桶，还是我的红帽子？"
				keys="← → 换一顶    E 戴上    X 先放下"
		"toss":
			fight.draw(u)
			var text=fight.words()
			line=text[0]
			keys=text[1]
		"paste":
			if step_at==3:
				line="奶奶    两张都写了，你挑一张。"
				keys="← → 出入平安、阖家欢乐    E 按实    X 先歇会儿"
			elif lit:
				line="奶奶    趁热乎，贴上去。"
				keys="E 或左键按实    X 先歇会儿"
			elif dabbed:
				line=["奶奶    先从右手起。","远然    这回我能自己够着了。","奶奶    横批。往左边儿抹。"][step_at]
				keys="按住空格或向下拖刷糨糊    F 奶奶来    X 歇一会儿" if step_at<2 else "按住空格或横着拖    F 奶奶来    X 歇一会儿"
			else:
				line="奶奶    锅刷子使短的那头，别捞上来个面疙瘩。"
				keys="按住空格或左键蘸糨糊    F 奶奶来    X 歇一会儿"
		"build":
			if not frozen:
				line="父亲    一圈压着一圈。别全给堵死了，得透气。"
				keys="正中时按空格或左键    F 搭把手    X 一会儿再来"
			else:
				line="父亲    还有片黄纸，塞进去。"
				keys="E 松手    X 先放下"
		"serve":
			if serving.size()==3:
				line="远然    桌子腿好像短了一截。"
				keys="E 叫他们来端碗"
			elif handoff<=.0:
				line=SEATS[serving.size()]+"    ·    "+FOOD[aim]
				keys="点锅里或 ← → 选菜、E 舀起    F 奶奶帮忙    X 先放下"
				if lit:keys="E 或点一下，盛进碗里    X 先放下"
				var pos=mouth if lit else tip
				u.draw_arc(pos,26.,.66,2.42,21,HONEY,2.94,true)
	if ttl>.0:line=note
	u.draw_texture_rect(u.grad,Rect2(0,y-146.,x*2,147.),false,Color(1.,1.,1.,.934))
	d.print_ink(u,line,Vector2(x,h-43.),28 if u.large else 25,INK,d.hand,1,4,x*1.852)
	d.print_ink(u,keys,Vector2(x,h),23 if u.large else 21,GREY,d.hand,1,3,x*1.892)
