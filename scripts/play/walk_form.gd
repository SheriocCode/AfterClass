extends RefCounted
# A voluntary detour during duty. It holds the chalkboard phase open, just
# like a pocket conversation, including when the writer puts the pen down.
const Way=preload("res://scripts/play/waybill.gd")
const HERE=Vector3(-.109,1.099,-3.765)
const TARGETS={"walkform":[HERE+Vector3.UP*.01,"和小满画放学路线","",2.14]}
const HAND=Rect2(1030,304,374,61)
const SLIP=Rect2(1030,370,374,61)
const FLIP=Rect2(1030,438,374,61)
const UNDO=Rect2(1030,508,374,61)
const OUT=Rect2(1030,577,374,61)
const TAB=Rect2(990,429,46,139)
var form=preload("res://scripts/ui/carbon_copy.gd").new()
var prop
var dots=[]
var copied=0
var focus=0
var lifted=false
var under=true
var at_stop=false
var dragging=false
var pointing=-1
var her=.0
var show_time=.0
var pressed=0
var sealed=false
var notice=""
var timeout=.0

func table(g):
	var playable=g.phase in ["duty","erase"]
	if playable and not prop:
		prop=g.room.load_set("WalkForm06")
		prop.find_child("RostrumClose",true,false).hide()
		g.room.add_child(prop)
		prop.position=HERE
		prop.rotation.y=-.116
		g.room.ink("放 学 路 线",0,.00793,-.04,.029,"2b414c",0.,-PI*.5,prop).font=g.ui.press.hand
		g.room.ink("一 式 两 联",0,.00791,.009,.018,"9b4938",0.,-PI*.5,prop)
		for z in [-.074,-.016,.037,.054,.071,.088]:
			g.room.box(.0,.00749,z,.265,.00038,.00138,"647775",prop)
	if prop:prop.visible=playable and not g.read.has("pouch_way")

func begin(g):
	dots=[]
	copied=0
	focus=0
	lifted=false
	under=true
	at_stop=false
	dragging=false
	pointing=-1
	notice=""
	timeout=.0
	her=.0
	show_time=.0
	sealed=false
	pressed=0
	g.ui.dot=false
	g.ui.game=self
	g.ui.action=""
	g.ui.hint_time=0.
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	form.prepare(g,self)

func pause_note(txt):
	notice=txt
	timeout=2.45

func available(index):
	return not at_stop and not lifted and (index==0 or (dots.size()<2 and index not in dots)) and index in Way.CHOICES

func seek(delta):
	for n in Way.CHOICES.size():
		focus=posmod(focus+delta,Way.CHOICES.size())
		if available(Way.CHOICES[focus]):break

func cancel_press():dragging=false

func step(g,dt):
	timeout=maxf(.0,timeout-dt)
	if at_stop and not lifted and her<1.:
		var before=floori(her*48.)
		her=minf(1.,her+dt/(1.49+.264*dots.size()))
		if floori(her*48.)!=before:form.change(true)
		if before<36 and floori(her*48.)>=36:g.snd.fx("pencil",-20.,1.31)
	if at_stop and lifted and form.turn>.94:
		show_time+=dt
		var count=clampi(int(show_time/.37),0,3)
		if count!=pressed:
			pressed=count
			g.snd.fx("knock",-16.,.928-.058*pressed)
			form.change()
		if pressed==3:sealed=true
	form.sync(self,dt)

func close(g,done):
	cancel_press()
	g.ui.game=null
	g.ui.dot=true
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if done:
		var way=[dots.duplicate(),copied]
		g.read.pouch_way=way
		table(g)
		g.timeline=["陈小满|你别往同行人那栏里写了。","远然|我没写。","远然|我把笔递给她。最后一个远字自己拐了个弯，拖出一小截蓝尾巴。"]
		var missed=Way.hidden(way)
		if missed!=-1:
			g.timeline+=["陈小满|去"+Way.PLACES[missed][0]+"那一段，底下没印上。","远然|用不用补？","陈小满|咱俩记得就行。"]
		elif not dots.is_empty():
			g.timeline+=["远然|要是问咱们为什么绕这么远呢？","陈小满|你就说，等一个走得很慢的人。"]
		else:
			g.timeline+=["陈小满|这么直。刚才跟你说的话都还没说完呢。","远然|那……咱俩走慢点儿。"]
		g.timeline+=["远然|可是你从东门出去，不就该往左拐吗？","陈小满|嗯。","远然|那你画到车站干什么？","陈小满|送你呀。等你上车，我自己再走回来。"]
		g.snd.fx("paper",-13.,.88)
	else:
		g.read.erase("pouch_route")
		g.timeline=[]
		g.snd.fx("paper",-15.,1.1)
	g.advance()

func flip(g):
	cancel_press()
	lifted=not lifted
	if lifted and at_stop:her=1.
	timeout=.0
	g.snd.fx("paper",-13.,.98 if lifted else 1.18)
	form.change()

func slip(g):
	if lifted or at_stop:return
	under=not under
	timeout=.0
	g.snd.fx("paper",-17.,1.36 if under else .735)
	form.change()

func undo(g):
	if not at_stop and dots.is_empty():
		pause_note("还没落笔呢。")
		return
	if lifted:flip(g)
	cancel_press()
	timeout=.0
	if at_stop:at_stop=false
	else:
		focus=Way.CHOICES.find(dots.pop_back())
		copied&=(1<<dots.size())-1
	her=.0
	show_time=.0
	pressed=0
	sealed=false
	g.snd.fx("pencil",-16.,.73)
	form.change()

func choose(g,id):
	if not available(id):
		if not at_stop and not lifted:
			if id in dots:pause_note("这儿已经去过了。")
			elif id==3:pause_note("咱俩现在就在三班。")
			elif dots.size()>=2:pause_note("先到站。末班车要来了。")
			else:pause_note("这回走小圈的几处吧。")
		return
	timeout=.0
	g.snd.fx("pencil",-14.,1.048-.05*dots.size())
	if id==0:
		her=.0
		at_stop=true
		cancel_press()
	else:
		if under:copied|=1<<dots.size()
		dots.append(id)
		seek(1)
	form.change()

func proceed(g):
	if lifted:
		if not at_stop:flip(g)
		elif sealed:close(g,true)
	elif at_stop:flip(g)
	else:choose(g,Way.CHOICES[focus])

func hit(p):
	for j in Way.PLACES.size():
		var pos=Way.PLACES[j][2]
		if p.distance_to(pos)<32. or Rect2(pos+Way.PLACES[j][3]-Vector2(48,28),Vector2(96,39)).has_point(p):return j
	return -1

func input(g,ev,k,click):
	if ev is InputEventMouseButton and not ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT:cancel_press()
	if k in [KEY_X,KEY_C]:
		close(g,false)
		return
	if ev is InputEventMouse:
		var pos=form.center(g.ui).affine_inverse()*ev.position
		var id=hit(pos)
		var options=[HAND,SLIP,FLIP,UNDO,OUT]
		pointing=-1
		for j in options.size():
			if options[j].has_point(pos):pointing=j
		if ev is InputEventMouseMotion and dragging and not (ev.button_mask&MOUSE_BUTTON_MASK_LEFT):cancel_press()
		if click and pointing!=-1 and form.listed(self,pointing):k=[KEY_E,KEY_SPACE,KEY_F,KEY_Z,KEY_X][pointing]
		elif click and TAB.has_point(pos):k=KEY_SPACE
		elif ev is InputEventMouseButton and ev.pressed:
			match ev.button_index:
				MOUSE_BUTTON_RIGHT:k=KEY_SPACE
				MOUSE_BUTTON_WHEEL_UP:k=KEY_LEFT
				MOUSE_BUTTON_WHEEL_DOWN:k=KEY_RIGHT
		if not lifted and not at_stop and id!=-1 and not k:
			if available(id) and focus!=Way.CHOICES.find(id):
				focus=Way.CHOICES.find(id)
				form.change()
			if click:
				dragging=id==3 or available(id)
				if id!=3:choose(g,id)
			elif dragging and available(id) and pos.distance_to(Way.PLACES[id][2])<25.:choose(g,id)
			return
	elif k:pointing=-1
	match k:
		KEY_E,KEY_ENTER,KEY_KP_ENTER:proceed(g)
		KEY_X:close(g,false)
		KEY_SPACE:slip(g)
		KEY_F:flip(g)
		KEY_BACKSPACE,KEY_Z:undo(g)
		KEY_LEFT,KEY_UP,KEY_A,KEY_W,KEY_RIGHT,KEY_DOWN,KEY_D,KEY_S:
			seek(-1 if k in [KEY_LEFT,KEY_UP,KEY_A,KEY_W] else 1)
			form.change()

func draw(u):form.draw(u,self)
