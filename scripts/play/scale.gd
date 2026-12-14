extends RefCounted
# A spring scale with an unreliable second set of graduations.
# No score or lock. We can weigh, remove, examine or leave any book.
const Ink=preload("res://scripts/ui/paper_ink.gd")
const Stand=preload("res://scripts/world/salvage.gd")
const Names=["物理讲义","周练合订本","听力训练"]
const Numerals="零一二三四五六七八九"
var bench
var old=[]
var active=false
var opened=false
var selected=0
var sold=[]
var seen=0
var torn=false
var press=false
var rip=0.
var fly=0.
var dragging=false
var drag_from=Vector2.ZERO
var inspect=false
var bill=false
var age=0.
var stamp=0.
var fear=0.
var last=0.
var whack=-1.
var brief=""
var hold=.0
var hover=-1
var cursor=Vector2(-1,-1)

func begin(g):
	bench=g.resale.stand
	active=true
	old=[g.player.transform,g.eye.transform,g.eye.fov,g.snd.air.volume_db,g.snd.hum.volume_db,g.room.env.fog_light_color,g.room.env.fog_density,g.term.motor.light_energy,g.room.env.ambient_light_color]
	age=0.
	fear=0.
	last=0.
	fly=0.
	hold=0.
	whack=-1.
	selected=0
	sold=[]
	bill=false
	opened=false
	hover=-1
	torn=g.read.get("paper_torn",false)
	seen=g.read.get("paper_seen",0)
	rip=1. if torn else 0.
	cancel_press()
	bench.show_at(g,true)
	g.ui.game=self
	g.ui.hint_time=0.
	g.ui.action=""
	g.ui.date_time=0.
	g.hold_view(bench.root.to_global(Vector3(0,-.217,1.078)),bench.root.to_global(Vector3(0,1.042,.157)),39.)
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	g.snd.fx("paper",-11,.933)

func cancel_press():
	press=false
	dragging=false
	inspect=false
	if not torn:rip=0.

func ghost():
	return selected==1 and opened and not torn and not bill

func grams():
	return Stand.weighed(sold,torn)

static func cents(mass):
	# Eight jiao per jin. The stall owner rounds the amount to a jiao.
	return roundi(float(mass)*.016)*10

func spoken():
	var sum0=cents(grams())
	var yuan=floori(sum0*.01)
	var jiao=floori(sum0*.1)%10
	return (Numerals[yuan]+"块" if yuan else "")+(Numerals[jiao]+("毛" if not yuan else "") if jiao else "整")

func tell(g,s,span=3.):
	brief=s
	hold=span
	g.ui.remember("周远",s)

func choose(g,j):
	if j==selected:return
	selected=j
	g.snd.fx("paper",-15,1.093+selected*.103)
	opened=false
	hold=0.
	cancel_press()

func page(g):
	cancel_press()
	opened=not opened
	g.snd.fx("paper",-11,.71 if opened else 1.36)
	hold=0.
	if not opened:return
	var was=seen&(1<<selected)
	seen|=1<<selected
	if selected==1 and not torn:
		g.snd.fx("bell",-15,.548)
		g.snd.fx("tick",-14,1.4)
		g.ui.remember("校内广播","去皮。去掉姓名，只报位次。")
	elif not was:
		if selected==0:tell(g,"我俩借来借去，他说这回真送我了。")
		elif selected==2:tell(g,"每次听到这儿，她都要把耳机分给我一只。")

func lift(g):
	cancel_press()
	if selected in sold:
		sold.erase(selected)
		g.snd.fx("slide",-8,1.611)
		whack=-1.
	else:
		sold.append(selected)
		g.snd.fx("paper",-11,.691)
		whack=.164
	opened=false
	hold=0.

func tally(g,on):
	cancel_press()
	bill=on
	opened=false
	stamp=0.
	hold=0.
	g.snd.fx("slide",-15,1.619)
	if on:g.snd.fx("knock",-17,1.57)

func salvage(g,finish):
	if not active:return
	active=false
	cancel_press()
	var r=g.read
	r.paper_seen=seen
	r.paper_torn=torn
	if finish:
		r.paper_bill=true
		r.paper_sold=sold.duplicate()
		r.paper_grams=grams()
		g.timeline+=g.resale.receipt(g)
		g.snd.fx("tin",-14,.96)
	else:
		r.paper_wait=true
		g.timeline+=["收书的阿姨|不急。书搁我跟前儿，丢不了。"]
	g.player.transform=old[0]
	g.eye.transform=old[1]
	g.eye.fov=old[2]
	g.snd.air.volume_db=old[3]
	g.snd.hum.volume_db=old[4]
	g.room.env.fog_light_color=old[5]
	g.room.env.fog_density=old[6]
	g.term.motor.light_energy=old[7]
	g.room.env.ambient_light_color=old[8]
	g.ui.lens.set_shader_parameter("fright",0.)
	g.ui.lens.set_shader_parameter("cold",0.)
	g.ui.game=null
	g.focusing=false
	bench.rest(r)
	g.saves.remember_walk(g)
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	g.advance()

func rag(g):
	fly=.876
	torn=true
	cancel_press()
	rip=1.
	g.snd.fx("paper",-6,1.571)
	g.snd.fx("note",-16,1.34)
	tell(g,"纸条上还挨着的人，早就不坐一块儿了。",4.)

func tension(g,dt):
	var glitch=ghost() and bench.pose[1]>.48
	bench.shade(glitch)
	fear=move_toward(fear,1. if glitch else 0.,dt*(1.926 if glitch else 1.51))
	if glitch:
		last-=dt
		if last<=0.:
			last=.706
			g.snd.fx("tick",-17,.612)
	g.ui.lens.set_shader_parameter("fright",.37*fear)
	g.ui.lens.set_shader_parameter("cold",.81*fear)
	var env=g.room.env
	env.fog_light_color=old[5].lerp(Color("4a5e68"),fear)
	env.fog_density=old[6]+.086*fear
	env.ambient_light_color=old[8].lerp(Color("b8cbdd"),fear)
	g.term.motor.light_energy=old[7]*(1.-.84*fear)
	g.snd.air.volume_db=old[3]-14.*fear
	g.snd.hum.volume_db=old[4]+22.*fear
	if ghost() and not torn:
		if press:rip=minf(1.,rip+dt*1.017)
		elif not dragging:rip=move_toward(rip,0.,dt*3.3)
		if rip>=.987:rag(g)
	if fly>0.:fly=move_toward(fly,1.6,1.77*dt)
	bench.tear(rip,fly if torn else rip)
	var on=sold.duplicate()
	if (opened or whack>0.) and selected in on:on.erase(selected)
	bench.tick(Stand.total(Stand.weighed(on,torn)),glitch,dt)

func step(g,dt):
	if not active:return
	age+=dt
	hold-=dt
	if whack>0.:
		whack-=dt
		if whack<=0.:
			g.snd.fx("knock",-12,.637)
			g.snd.fx("tin",-23,1.465)
			bench.speed+=.128
	if bill:stamp+=dt
	bench.move(g,selected if not bill else -1,sold,opened,age,dt)
	tension(g,dt)

func tab(u,j):
	return Rect2(u.size.x*.5-393.+256.*j,u.size.y-139,247,63)
func answer(u,yes):
	return Rect2(u.size*.5+Vector2(3 if yes else -332,210),Vector2(329,96))
func area(u,where):
	var p=where/u.size
	if p.y>.795 or p.y<.091:return 0
	if p.x<=.354:return 1
	if p.x>.37 and p.x<.918:return 2
	return 0

func input(g,ev,k,click):
	var u=g.ui
	var btn=ev.button_index if ev is InputEventMouseButton and ev.pressed else 0
	var right=btn==MOUSE_BUTTON_RIGHT
	var leftup=ev is InputEventMouseButton and not ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT
	if ev is InputEventMouse:cursor=ev.position
	if bill:
		if right or k in [KEY_C,KEY_BACKSPACE] or (click and answer(u,false).has_point(cursor)):
			tally(g,false)
		elif k in [KEY_E,KEY_ENTER,KEY_SPACE] or click and answer(u,true).has_point(cursor):
			salvage(g,true)
		return
	if k==KEY_C or right:
		salvage(g,false)
		return
	if k in [KEY_ENTER,KEY_KP_ENTER]:
		tally(g,true)
		return
	if k==KEY_F and ghost():press=true
	if ev is InputEventKey and not ev.pressed and ev.keycode==KEY_F:press=false
	if k in [KEY_A,KEY_LEFT] or btn==MOUSE_BUTTON_WHEEL_UP:choose(g,posmod(selected-1,3))
	if k in [KEY_D,KEY_RIGHT] or btn==MOUSE_BUTTON_WHEEL_DOWN:choose(g,posmod(selected+1,3))
	if k in [KEY_1,KEY_2,KEY_3]:choose(g,k-KEY_1)
	if k in [KEY_SPACE,KEY_W,KEY_UP]:page(g)
	if k in [KEY_E,KEY_S,KEY_DOWN]:lift(g)
	if not ev is InputEventMouse:return
	hover=-1
	for i in 3:
		if tab(u,i).has_point(cursor):
			hover=i
			if click:
				if i==selected:page(g)
				else:choose(g,i)
				return
	if click:
		if Rect2(u.size.x-338,u.size.y-122,312,112).has_point(cursor):
			tally(g,true)
			return
		if Rect2(0,u.size.y-116,302,112).has_point(cursor):
			salvage(g,false)
			return
		if area(u,cursor)==1:
			lift(g)
			return
		if area(u,cursor)==2:
			drag_from=cursor
			inspect=true
			dragging=ghost()
	if inspect and ev is InputEventMouseMotion and dragging:
		rip=clampf((cursor.y-drag_from.y)/(u.size.y*.31),0.,1.)
		if rip>=.987:rag(g)
	if leftup and inspect:
		dragging=false
		inspect=false
		if cursor.x<drag_from.x-u.size.x*.178:lift(g)
		elif cursor.distance_to(drag_from)<16.:page(g)

func entry(u,s,p,px,c,f=null,center=1,w=0):
	u.press.print_ink(u,s,p,px,c,f if f else u.press.hand,center,2,w)

func slip(u):
	var d=u.press
	var offset=56.*exp(-stamp*21.)
	var mid=u.size*.5+Vector2(0,offset-43.)
	u.draw_rect(Rect2(0,0,u.size.x,u.size.y),Color("081722aa"))
	u.draw_set_transform(mid,-.023-.061*exp(-stamp*18.))
	var blue=Color("274d62")
	var red=Color("98372a")
	var ink=Color("363b3e")
	Ink.paper(u,Rect2(-405,-273,827,528),Color("bdbfa2"))
	Ink.paper(u,Rect2(-414,-280,820,523),Color("ede1c0"))
	for side in [-1.,1.]:
		for j in 21:u.draw_circle(Vector2(383*side,-257.+j*23.31),4.5,Color("aca480"),true,-1,true)
	d.print_ink(u,"东 门 旧 书    过 磅 单",Vector2(0,-199),41,red,d.sign,1)
	d.print_ink(u,"学生联",Vector2(-331,-232),21,red,d.header)
	d.print_ink(u,"№  2206",Vector2(330,-233),20,red,d.mono,2)
	d.rule(u,Vector2(-334,-174),Vector2(335,-174),red,2.)
	d.rule(u,Vector2(-334,-167),Vector2(335,-167),red,1.)
	var rows=["书     名","重  量   /   克","处    置"]
	for j in 3:d.print_ink(u,rows[j],Vector2([-203.,39.,236.][j],-119),24,red,d.header,1)
	for j in 3:
		var y=-71.+j*53
		d.rule(u,Vector2(-331,y-30),Vector2(326,y-30),Color(red,.67),1.31)
		d.print_ink(u,Names[j],Vector2(-206,y+7),30,blue,d.hand,1)
		d.print_ink(u,str(Stand.REAMS[j]-(5 if torn and j==1 else 0)) if j in sold else "—",Vector2(32,y+9),28,ink,d.mono,1)
		d.print_ink(u,"过秤" if j in sold else "带走",Vector2(238,y+9),29,blue,d.hand,1)
	d.rule(u,Vector2(-333,71),Vector2(329,71),red,2.)
	d.print_ink(u,"合计   "+str(grams())+" 克",Vector2(-316,125),28,ink,d.header)
	d.print_ink(u,"单价   0.80 元 / 斤",Vector2(-316,166),24,ink,d.body)
	d.print_ink(u,"￥ %.2f"%(cents(grams())*.01),Vector2(99,146),57,blue,d.mono,1)
	d.print_ink(u,"姓名栏不计重" if torn else "实付到角",Vector2(94,203),24,blue,d.hand,1)
	if stamp>.089:
		Ink.oval(u,Vector2(271,153),129.,94.,red,3.11,-.214)
		Ink.oval(u,Vector2(271,153),139.,104.,red,1.47,-.214)
		d.print_ink(u,"自 留" if sold.is_empty() else "复 核",Vector2(270,164),29,red,d.sign,1)
	u.draw_set_transform(Vector2.ZERO)
	for yes in [false,true]:
		var rect=answer(u,yes)
		var p=rect.get_center()+Vector2(0,13)
		entry(u,("E    收好小票" if sold else "E    全拿回去") if yes else "C    再翻翻",p,30,d.OCHRE if rect.has_point(cursor) or yes else d.CHALK,d.hand)
		if rect.has_point(cursor):d.rule(u,p+Vector2(-73,12),p+Vector2(81,10),d.OCHRE,1.69)

func draw(u):
	if bill:
		slip(u)
		return
	var d=u.press
	var h=u.size.y
	var w=u.size.x
	u.draw_texture_rect(u.grad,Rect2(0,h-238,w,239),false)
	var left=Vector2(w*.211,61.)
	var text="秤上    "+str(grams())+" 克"
	if ghost():
		text="校内广播    /    去皮。去掉姓名，只报位次。"
	elif opened and selected in sold:
		text="先拿下来，翻完还放回去。"
	var col=Color("ffb59c") if ghost() else d.CHALK
	if ghost() or hold>0.:
		u.draw_set_transform(Vector2(0,142),0.,Vector2(1,-1))
		u.draw_texture_rect(u.grad,Rect2(0,0,w,142),false,Color(1,1,1,.68))
		u.draw_set_transform(Vector2.ZERO)
		var msg=text if ghost() else brief
		entry(u,msg,Vector2(44,60),25,col,d.hand,0,569)
	if ghost():
		var tip="按住 F 或往下拖，撕开姓名栏"
		entry(u,tip,Vector2(w*.718,h-158),26,d.OCHRE)
	elif not opened:
		entry(u,text,Vector2(left.x,h-136),22,d.CHALK)
	for i in 3:
		var at=tab(u,i).get_center()
		var c=d.OCHRE if i==selected else (d.CHALK if hover==i else Color("bdceca"))
		entry(u,str(i+1),at-Vector2(98,-8),22,c,d.mono)
		entry(u,Names[i],at+Vector2(1,9),27 if i==selected else 25,c,d.hand)
		if i in sold:
			var a=at+Vector2(82,4)
			u.draw_polyline(PackedVector2Array([a+Vector2(-11,-2),a+Vector2(-2,5),a+Vector2(11,-13)]),d.OCHRE,2.88,true)
		if i==selected:
			Ink.oval(u,at-Vector2(98,0),37,38,c,2.)
			d.rule(u,at+Vector2(-69,21),at+Vector2(71,18),c,1.84)
	entry(u,"C   先放下",Vector2(115,h-65),25,d.MINT)
	entry(u,"回车    结账",Vector2(w-144,h-67),29,d.OCHRE)
	var action="从秤上拿回" if selected in sold else "放到秤上"
	var hints="滚轮 / ← →    另一本        空格    "+("合上" if opened else "翻开")+"        E    "+action
	entry(u,hints,Vector2(w*.5,h-30),24,d.CHALK,d.hand,1,w-522.)
