extends RefCounted
# Fruit numbers are stable across shuffles. Only the positions of pieces
# already laid down enter the save, never the player's moving spoon.
const Site=preload("res://scripts/world/peach_yard.gd")
const Pose=preload("res://scripts/play/proof_roll.gd")
const CENTER=[Vector2(-.302,.0),Vector2(.302,.0),Vector2(.0,-.306)]
const START=[0,0,0,1,1,1,1]
const DYE=Color("f6e8c6")
const LAMP=Color("edd49d")
const POINT=5
const TITLE=["小满的","我的","秋兰"]
var saved=[]
var pieces=[]
var selected=POINT
var carry=-1
var aim=1
var finger=Vector2.ZERO
var spoon=Vector3.ZERO
var extra=false
var hand=1
var age=.0
var title=""
var linger=.0
var site
var places=[]
var marks=[]
var rim=[]

static func valid(r):
	var bag=r.get("peach_portions",START)
	if not bag is Array or bag.size()!=START.size():return false
	if not r.get("peach_mug",false) is bool:return false
	for i in bag:
		if not i is int or i<0 or i>(2 if r.get("peach_mug",false) else 1):return false
	if bag.count(2)>1 or bag.count(0)>6 or bag.count(1)>6:return false
	if r.has("peach_served") and (not r.has("peach_portions") or r.peach_served!=share(bag)):return false
	return true

static func share(bag):
	if 2 in bag:return "apron" if bag[POINT]==2 else "cup"
	return "her" if bag.count(0)>bag.count(1) else "me"

static func plate(site_now,bag,lift=-1):
	var pass_number=[0,0,0]
	var out=[]
	for i in range(bag.size()):
		# Leave an empty place for a slice that's just been lifted.
		var dish=bag[i]
		var slot=pass_number[dish]
		var qty=bag.count(dish)
		var xf=site_now.fruit_start[i]
		var center=CENTER[dish]
		var h=.089
		if dish==2:
			xf.basis=xf.basis.scaled(Vector3.ONE*.78)
		elif bag==START:
			out.append(xf.origin)
			if i!=lift:site_now.fruit[i].transform=xf
			continue
		else:
			var a=slot*TAU/qty+.113*dish+.19
			var r=[.0,.0,.063,.076,.082,.087,.094][qty]
			center+=Vector2(sin(a),cos(a))*r
			xf.basis=Basis(Vector3.UP,a-[ -1.04,-.29,.43,1.36,-.35,-1.25,-.46][i])
		pass_number[dish]+=1
		xf.origin=Site.TABLE+Vector3(center.x,h,center.y)
		out.append(xf.origin)
		if i!=lift:site_now.fruit[i].transform=xf
	return out

func begin(g):
	site=g.peach.land
	saved=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible,g.ui.dot]
	pieces=g.read.get("peach_portions",START).duplicate()
	extra=g.read.has("peach_mug")
	g.ui.game=self
	site.alone=true
	g.girl.hide()
	g.ui.dot=false
	g.ui.action=""
	g.ui.date_time=.0
	g.ui.hint_time=.0
	var table=Site.P+Site.TABLE
	var narrow=maxf(1.,1.574/maxf(.5,g.ui.size.aspect()))
	g.hold_view(table+Vector3(.0,1.207*narrow-1.58,.301*narrow),table+Vector3(.0,.059,-.034),46.)
	age=.0
	linger=.0
	carry=-1
	hand=1
	places=plate(site,pieces)
	select(POINT)
	spoon=site.spoon_heads[hand].position
	refresh(g,.0)
	say("陈小满    你别捞光了。给我留个红心儿的。",3.912)
	if extra:say("陈小满    那个缸子里搁一块就行。多了她往回送。",3.249)

func select(i):
	selected=i
	aim=pieces[i]
	var p=places[i]-Site.TABLE
	finger=Vector2(p.x,p.z)

func say(words,duration=2.554):
	title=words
	linger=duration

func cancel_press():
	pass

func destination(dish):
	if dish==2 and not extra:
		say("陈小满    给我妈分？窗台上有个搪瓷缸子。按 X 去拿。",4.275)
		return
	if carry>=0:
		aim=dish
		finger=CENTER[dish]
		return
	var target=pieces.find(dish)
	if target>=0:select(target)
	else:say("碗里空了。" if dish!=2 else "陈小满    你先从碗里舀一块儿。")

func mouse(delta):
	finger=(finger+delta*.001119).clamp(Vector2(-.45,-.382),Vector2(.45,.167))
	var best=1.
	if carry>=0:
		for i in range(3 if extra else 2):
			var d=finger.distance_to(CENTER[i])
			if d<best:
				best=d
				aim=i
	else:
		for i in range(pieces.size()):
			var p=places[i]-Site.TABLE
			var d=finger.distance_to(Vector2(p.x,p.z))
			if d<best:
				best=d
				aim=pieces[i]
				selected=i

func lift(g):
	if carry<0:
		carry=selected
		hand=0 if pieces[carry]==0 else 1
		aim=pieces[carry]
		g.snd.fx("tick",-18.,1.53)
		say("就是这块。" if carry==POINT else "轻点儿，滑。",1.356)
	else:
		if pieces[carry]!=aim and pieces.count(aim)>=(1 if aim==2 else 6):
			say("缸子里已经有一块了。" if aim==2 else "碗满了，筷子都插不下。")
			g.snd.fx("tick",-18.,.74)
			return
		var changed=pieces[carry]!=aim
		pieces[carry]=aim
		places=plate(site,pieces)
		g.snd.fx("splash" if g.snd.bank.has("splash") else "slide",-22.,1.489)
		if changed:
			say(["陈小满    别净往我这边儿拨。","陈小满    还是你这碗深。","吴秋兰    水给妈留着啊。"][aim])
		else:linger=.0
		select(carry)
		carry=-1

func input(g,e,k,click):
	if k==KEY_X:
		done(g,false)
		return
	if k in [KEY_E,KEY_ENTER,KEY_KP_ENTER]:
		if carry<0:done(g,true)
		else:lift(g)
		return
	if k in [KEY_A,KEY_LEFT,KEY_1]:destination(0)
	elif k in [KEY_D,KEY_RIGHT,KEY_2]:destination(1)
	elif k in [KEY_W,KEY_UP,KEY_3]:destination(2)
	elif k in [KEY_S,KEY_DOWN]:destination(0 if finger.x<0. else 1)
	elif k==KEY_TAB:
		if carry<0:select(posmod(selected+(-1 if e.shift_pressed else 1),7))
		else:destination(posmod(aim+1,3 if extra else 2))
	elif k==KEY_F:
		if carry>=0:
			select(carry)
			carry=-1
			say("陈小满    好了，搁回去了。")
		elif not extra:say("陈小满    我妈爱喝罐头水。窗户跟前有她的缸子。",3.7)
		else:
			select(POINT)
			say("陈小满    找着了。这块儿挨着核。")
	elif k==KEY_SPACE or click:lift(g)
	elif e is InputEventMouseMotion:mouse(e.relative)
	elif e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT and carry>=0:
		select(carry)
		carry=-1

func refresh(g,dt):
	var target=places[selected]
	if carry>=0:
		var c=CENTER[aim]
		target=Site.TABLE+Vector3(c.x,.152,c.y)
	var center=CENTER[aim]
	var p=target-Site.TABLE
	var angle=atan2(p.x-center.x,p.z-center.y)
	if carry>=0 or aim==2:angle=.47 if hand==1 else -.42
	var head=site.spoon_heads[hand]
	var other=site.spoon_heads[1-hand]
	other.transform=site.spoon_start[1-hand]
	var raised=.032+.007*sin(5.*age) if carry<0 else .031
	spoon=spoon.lerp(target+Vector3.UP*raised,1.-exp(-dt*17.))
	head.position=spoon
	head.rotation.y=lerp_angle(head.rotation.y,angle-(.54 if hand==1 else -.54),1.-exp(-dt*19.))
	if carry>=0:
		var xf=site.fruit_start[carry]
		xf.origin=spoon+Vector3.UP*.032
		xf.basis=Basis(Vector3.FORWARD,.185*sin(age*4.)) * xf.basis
		site.fruit[carry].transform=xf
	marks.clear()
	rim.clear()
	for j in range(3 if extra else 2):
		var d=CENTER[j]
		var ctr=Site.P+Site.TABLE+Vector3(d.x,.106,d.y)
		var q=g.eye.unproject_position(ctr)
		var r=q.distance_to(g.eye.unproject_position(ctr+Vector3.RIGHT*(.064 if j==2 else .16)))
		marks.append(q)
		rim.append(r)
	var dot=target if carry>=0 else places[selected]
	focus=g.eye.unproject_position(Site.P+dot)
	if carry<0 and aim==2:focus=marks[2]

var focus=Vector2.ZERO
func step(g,dt):
	age+=dt
	linger=maxf(.0,linger-dt)
	refresh(g,dt)

func done(g,finish):
	var r=g.read
	if finish or not r.has("peach_served"):r["peach_portions"]=pieces.duplicate()
	r["peach_at"]=3
	var first=not r.has("peach_served")
	if finish:
		r["peach_served"]=share(pieces)
		g.snd.fx("note",-20.,.994)
		g.timeline=g.story["peach_"+r.peach_served].duplicate(true) if first else ["陈小满|你看，还能吃上第二回。"]
		if pieces[POINT]==1 and pieces.count(1)<4:g.timeline.insert(1,"远然|我把那块儿沾着桃核印的拨给了自己。")
		if not extra and first:g.timeline.push_back("远然|她端着两只碗转了个圈，匀出半碗罐头水，冲窗台努了下嘴。")
		if first:g.timeline.append("陈小满|瓶子你记得拿上啊。空了才好玩。")
	site.alone=false
	site.display(g)
	Pose.pose_back(g,saved)
	g.advance()

func draw(u):
	var w=u.size.x
	var h=u.size.y
	var s=minf(w/1280.,h/720.)
	var hand_font=u.press.hand
	var n=26 if u.large else 23
	var sub=23 if u.large else 19
	for j in range(marks.size()):
		var c=marks[j]
		var ink=LAMP if j==aim else DYE
		var off=Vector2(.0,rim[j]+31.*s)
		if j==2:off=Vector2(rim[j]+57.*s,7.*s)
		if carry>=0 and j==aim:
			u.draw_arc(c,rim[j]+6.*s,.26*PI,.937*PI,36,Color(ink,.888),2.52*s,true)
			u.draw_arc(c,rim[j]+8.*s,1.31*PI,1.91*PI,36,Color(ink,.722),1.84*s,true)
		u.press.print_ink(u,TITLE[j],c+off,n,ink,hand_font,1,3,166.*s)
	if carry<0:
		var r=maxf(18.*s,rim[0]*.336)
		u.draw_arc(focus,r*1.03,.061,TAU*.739,36,Color(.28,.14,.06,.739),4.*s,true)
		u.draw_arc(focus,r,.061,TAU*.714,36,DYE,2.3*s,true)
		u.draw_circle(focus+Vector2.UP*(r+4.*s),2.7*s,DYE)
	var tip="陈小满    等你盛呢。" if carry<0 else "往哪儿搁？"
	if linger>.0:tip=title
	u.draw_texture_rect(u.grad,Rect2(.0,h-155.*s,w,156.*s),false,Color(1.,1.,1.,.914))
	u.press.print_ink(u,tip,Vector2(w*.5,h-78.*s),n,DYE,hand_font,1,3,w*.88)
	var how="鼠标或 Tab  挑一块       空格  舀起       F  问小满       E  开吃"
	if carry>=0:how=("←  ↑  →  选碗或缸子" if extra else "←  →  选一只碗")+"       空格  舀进去       F  放回去"
	u.press.print_ink(u,how,Vector2(w*.5,h-32.*s),sub,LAMP,hand_font,1,3,w*.745)
	u.press.print_ink(u,"X   起身",Vector2(w-31.*s,h-32.*s),sub,DYE,hand_font,2,3,w*.155)
