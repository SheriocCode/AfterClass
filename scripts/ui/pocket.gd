extends RefCounted
# The visible edge is deliberately small. The pocket only lights up for
# side conversations, never to demand a particular route.
const Notes=preload("res://scripts/play/things.gd")
const Hatch=preload("res://scripts/ui/doodles.gd")
const Letter=preload("res://scripts/ui/edition.gd")
const Honey=Letter.WHEAT
const Milk=Letter.MILK
const Faint=Letter.PENCIL
const VISIBILITY=Rect2(-617,-260,426,71)
const Lip=Rect2(424,-387,238,71)
const TURN=Rect2(197,143,292,70)
const MEASURE=Rect2(47,-334,565,468)
const ACT=Rect2(18,301,601,92)
const ROAD=Rect2(-680,303,202,85)
const BACK=Rect2(-465,303,187,85)
var prop=preload("res://scripts/ui/touchable.gd").new()
var opened=false
var mode=2
var talking=false
var slide_lid=false
var borrowed=false
var after_show=false
var old_key=""
var list=[]
var actions={}
var hot=""
var cursor=0
var remember=""
var visible=false
var near_ink=false
var switch_time=.0
var item_name=""
var over=-1
var pin={}
var aim=.0
var on_screen=true
var anchoring=""
var carried=""
var fade=.0
var scope=""
var crumbs=[]

func verb(id):
	if id=="coin" and after_show:return "给查寝的阿姨留块糖"
	if borrowed:
		if id=="lend":return "摸摸桌角那行字"
		if id=="desk":return "看看桌角留下的字"
	return Notes.USES[id][4]

func pending(item):
	return actions.get(item,"")

static func at(g,id):
	if g.west.active and id in g.west.OBJECTS:return g.west.CENTER+g.west.OBJECTS[id][0]
	return g.spots[id][0]

func ensure(g):
	var current=Notes.day(g)
	var modified=current+"."+str(g.read.size())
	if modified==old_key:return
	old_key=modified
	borrowed=g.read.has(Notes.key("borrow"))
	after_show=g.read.has("ferry_port")
	var before=list.duplicate()
	list=Notes.carry(g)
	actions.clear()
	for id in Notes.USES:
		var def=Notes.USES[id]
		if current not in def[0].split(" "):continue
		if g.read.has(Notes.key(id)) or def[1] not in list:continue
		if current=="west" and not def[2] in g.west.OBJECTS:continue
		if current!="west" and not g.spots.has(def[2]):continue
		actions[def[1]]=id
	if current!=scope or (pin.has("use") and pin.use!="" and not pin.use in actions.values()):
		if current!=scope:
			crumbs.clear()
			remaining=.0
			peek=""
		pin.clear()
		hot=""
		scope=current
		if remember not in list:remember=""
	carried=g.read.get("pouch_keep","")
	if carried!="" and carried in list:
		list.erase(carried)
		list.push_front(carried)
	if not before.is_empty() and mode==1:
		for id in list:
			if id not in before:
				switch_time=3.52
				item_name=Notes.OBJECT[id][0]
				break

func watch(g):
	hot=""
	var best=-1.
	for id in actions.values():
		var def=Notes.USES[id]
		if id=="coin" and g.dorm.paper_first(g):continue
		if not g.west.active and g.studio.land.running and not g.studio.land.approached(g.player.position-g.studio.P,def[2]):continue
		if not g.west.active and g.batch.land.running and not g.batch.land.approached(g.player.position-g.batch.P,def[2]):continue
		if not g.west.active and g.loft.land.running and not g.loft.land.approached(g.player.position-g.loft.P,def[2]):continue
		var p=at(g,def[2])
		var delta=p-g.eye.global_position
		var limit=(g.west.OBJECTS[def[2]][2] if g.west.active else g.spots[def[2]][3])+.18
		if delta.length()>limit:continue
		var dot=-g.eye.global_basis.z.dot(delta.normalized())
		if dot<(.5 if delta.length()<1.16 else .818):continue
		if dot>best:
			best=dot
			hot=id

func flag(g,where,words,spot,use_id=""):
	pin={"at":where,"tag":spot,"name":words,"use":use_id,"day":Notes.day(g)}
	point(g)

func arrive(g):
	var next=pin.get("beyond","")
	if next in ["photo_tray","photo_clip"]:return
	if next in g.mill.TARGETS or next in g.orchard.TARGETS or next in ["shade_cards","shade_cot","patch_stable"]:
		flag(g,g.spots[next][0],pin.name,next)
		return
	pin.clear()

func point(g):
	if pin.is_empty():return
	if pin.day!=Notes.day(g):
		pin.clear()
		return
	var destination=pin.at
	if g.peach.land.running and not g.west.active:destination=g.peach.land.route(g.player.position-g.peach.P,pin.at)
	if g.studio.land.running and not g.west.active:destination=g.studio.land.route(g.player.position-g.studio.P,pin.at)
	if g.batch.land.running and not g.west.active:destination=g.batch.land.route(g.player.position-g.batch.P,pin.at)
	if g.loft.land.running and not g.west.active:destination=g.loft.land.route(g.player.position-g.loft.P,pin.at)
	if g.field.land.running and not g.west.active:destination=g.field.land.up.waypoint(g.player.position,pin.at)
	if g.north.running and pin.tag.begins_with("tile_"):
		var entry=g.north.land.Blue.ORIGIN
		var here=g.player.position-entry
		if here.z>1.31 and here.x>5.442:destination=g.north.P+Vector3(-3.673,1.4,-5.375)
		elif here.z>1.242 and absf(here.x)>.444:destination=entry+Vector3(.0,1.43,2.364)
		elif here.z>-.56:destination=entry+Vector3(.0,1.43,-.879)
		elif (here.x+1.079)*(pin.at.x-entry.x+1.079)<.0:destination=entry+Vector3(-1.079,1.43,-2.131)
	if g.north.running and not g.west.active and not g.late_summer.land.active:
		var p=g.player.position-g.north.P
		if pin.tag in g.mill.TARGETS or pin.tag=="wrong_address":
			if g.north.land.Blue.inside(g.player.position):destination=g.north.land.Blue.ORIGIN+Vector3(0,1.27,.663)
			elif p.x< -3.412:destination=g.north.P+Vector3(-2.021,1.214,-5.401)
			elif p.x< -2.073:destination=g.north.P+Vector3(-.371,1.21,-5.401)
			elif p.z>7.921 and absf(p.x)>1.676:destination=g.north.P+Vector3(0,1.46,8.157)
			elif absf(p.z+7.341)>1.034 and p.x<2.366:destination=g.north.P+Vector3(.717,1.36,-7.321)
			elif p.x<3.62 and pin.tag!="wrong_address":destination=g.north.P+Vector3(4.122,1.273,-7.36)
		elif g.mill.Yard.inside(g.player.position):destination=g.north.P+g.mill.Yard.GATE
		if g.orchard.uphill(g) or pin.tag in g.orchard.TARGETS and not g.mill.Yard.inside(g.player.position):
			destination=g.orchard.guide(g,destination)
	var d=destination-g.eye.global_position
	aim=wrapf(atan2(-d.x,-d.z)-g.player.rotation.y,-PI,PI)
	var end=pin.tag
	near_ink=(pin.use==hot if pin.use!="" else (g.west.station if g.west.active else g.active)==end)

func tick(g,dt):
	var u=g.ui
	visible=g.can_browse() and not u.final and not g.focusing and not g.visitor.waiting_for(g)
	on_screen=visible and not Notes.day(g) in Notes.FEVER
	if not visible:
		remaining=.0
		return
	remaining=maxf(.0,remaining-dt)
	finger=maxf(.0,finger-dt)
	ensure(g)
	if on_screen and (crumbs.is_empty() or crumbs.back().distance_to(g.player.position)>.544):
		crumbs.append(g.player.position)
		if crumbs.size()>64:crumbs.pop_front()
	watch(g)
	point(g)
	fade=minf(fade+dt*2.5,1.)
	switch_time=maxf(0.,switch_time-dt)

func select(g,n):
	var step_by=signi(n-cursor)
	anchoring=""
	cursor=posmod(n,list.size())
	remember=list[cursor]
	over=-1
	prop.select(g,remember,step_by)
	g.ui.journal.rustle()

func open(g,item=""):
	ensure(g)
	watch(g)
	opened=true
	if item!="" and item in list:remember=item
	elif remaining>.0 and peek in list:remember=peek
	elif hot!="":remember=Notes.USES[hot][1]
	remaining=.0
	anchoring=""
	select(g,list.find(remember) if remember in list else 0)
	g.pause_game(true)

func close(g):
	if not opened:return
	opened=false
	prop.drag=false
	if prop.view:prop.view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.pause_game(false)
	if g.ui.final:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func change_mode(g):
	remaining=.0
	mode=(mode+1)%3
	g.score.store_settings(g)
	if not opened:g.ui.tip(["口袋藏好了，按 I 仍能翻。","走动时露出口袋，滚轮翻一翻。","只在物件能用的时候提醒。"][mode],2.76)

func act(g,forced=""):
	if not g.can_browse() or g.ui.final or g.focusing or g.visitor.waiting_for(g):return false
	ensure(g)
	watch(g)
	if forced!="" and forced in actions.values() and g.active==Notes.USES[forced][2]:hot=forced
	if hot=="" or (forced!="" and hot!=forced):return false
	var def=Notes.USES[hot]
	var id=hot
	var spot=at(g,def[2])
	if pin.get("use")==id:pin.clear()
	g.read[Notes.key(id)]=true
	if not g.term.stamp.begin(g,id):g.snd.fx(def[5],-13.,.996,spot)
	g.ui.action=""
	g.ui.bike_talk=0.
	g.ui.guide=Vector2.ZERO
	g.ui.hint_time=0.
	g.ui.date_time=.0
	g.idle=0.
	talking=true
	g.pending=g.phase
	g.timeline=Notes.action(id,g.read)
	hot=""
	g.advance()
	return true

func finish(g):
	g.term.stamp.finish(g)
	talking=false
	old_key=""
	g.saves.remember_walk(g)
	g.ui.caption=""
	if not g.west.active:g.update_target()

func keep(g):
	var name=list[cursor]
	var same=carried==name
	g.read["pouch_keep"]="" if same else name
	old_key=""
	ensure(g)
	g.saves.remember_walk(g)
	select(g,list.find(name))
	anchoring="放回里层了。" if same else "这件就搁在外兜。"

func press(g):
	var name=list[cursor]
	var use_id=pending(name)
	if use_id=="":
		keep(g)
		return
	var again=pin.get("use")==use_id
	close(g)
	var def=Notes.USES[use_id]
	if hot==use_id:
		act(g)
	elif again:pin.clear()
	else:flag(g,at(g,def[2]),def[3],def[2],use_id)

func where(g):
	var id=Notes.OBJECT[list[cursor]][3]
	if list[cursor]=="Note" and g.phase in ["dub","dub_gate","bags","swipe","walkout"]:id=g.phase
	if g.west.active:id="west"
	var atlas=g.ui.atlas
	close(g)
	atlas.open(g)
	atlas.page(g,3)
	atlas.county.enter(atlas,id)
	atlas.county.belonging=list[cursor]
	atlas.county.stuck_to=atlas.county.current_id()

func row(n):
	return Rect2(-642.,-158.+n*73.,512.,70.)

func input(g,e,k,click):
	var wheel=e.button_index if e is InputEventMouseButton and e.pressed else 0
	if k in [KEY_I,KEY_ESCAPE,KEY_TAB] or wheel==MOUSE_BUTTON_RIGHT:
		close(g)
		return
	if k==KEY_N:
		close(g)
		g.ui.atlas.open(g)
		g.ui.atlas.page(g,4)
		return
	if k in [KEY_M,KEY_G]:
		where(g)
		return
	if k==KEY_B:
		close(g)
		g.ui.journal.open(g)
		return
	if k==KEY_F4:change_mode(g)
	if k in [KEY_W,KEY_A,KEY_UP,KEY_LEFT] or wheel==MOUSE_BUTTON_WHEEL_UP:select(g,cursor-1)
	if k in [KEY_S,KEY_D,KEY_DOWN,KEY_RIGHT] or wheel==MOUSE_BUTTON_WHEEL_DOWN:select(g,cursor+1)
	if k in [KEY_E,KEY_ENTER]:
		press(g)
		return
	if k==KEY_SPACE:keep(g)
	if k==KEY_F:prop.flip()
	if not e is InputEventMouse:return
	var p=e.position-g.ui.size*.5
	if prop.drag:
		if e is InputEventMouseMotion:prop.spin(p)
		elif e is InputEventMouseButton and not e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			prop.drag=false
			if not prop.shifted:prop.flip()
		return
	over=-1
	for i in list.size():
		if row(i).has_point(p):
			over=i
			if click:select(g,i)
			return
	if not click:return
	if VISIBILITY.has_point(p):change_mode(g)
	elif Lip.has_point(p):close(g)
	elif ROAD.has_point(p):where(g)
	elif BACK.has_point(p):
		close(g)
		g.ui.journal.open(g)
	elif ACT.has_point(p):press(g)
	elif TURN.has_point(p):prop.flip()
	elif MEASURE.has_point(p):prop.handle(p)

func draw(u):
	var p=u.press
	p.lamplight(u,.57)
	u.draw_set_transform(u.size*.5)
	prop.paint(u)
	u.draw_set_transform(Vector2.ZERO)
	u.draw_texture_rect(u.grad,Rect2(0,u.size.y*.604,u.size.x,u.size.y*.396),false,Color(1,1,1,.73))
	var mid=u.size*.5
	var mouse=u.get_local_mouse_position()-mid
	u.draw_set_transform(mid)
	var item=list[cursor]
	var data=Notes.OBJECT[item]
	p.print_ink(u,"口 袋",Vector2(-604,-269),53,Milk,p.hand,0,1)
	var hint=["走路时收起来","走路时摊开","用得上时才露面"][mode]
	p.print_ink(u,"F4    "+hint,Vector2(-601,-215),23,Honey if VISIBILITY.has_point(mouse) else Faint,p.hand,0,1)
	p.print_ink(u,"I    收起来",Vector2(623,-339),23,Honey if Lip.has_point(mouse) else Faint,p.hand,2,1)
	for j in list.size():
		var name=list[j]
		var base=row(j).position+Vector2(63,42)
		var active=j==cursor
		var tint=Honey if active or j==over else Milk
		Hatch.mark(u,name,base-Vector2(8,10),tint,1.024 if active else .919,[-.121,.214,-.213,.177,-.228,.14][j%6])
		if active:p.corner(u,base-Vector2(49,7),tint)
		p.print_ink(u,Notes.OBJECT[name][0],base+Vector2(54,0),32 if active else 28,tint,p.hand,0,1,216)
		var detail=""
		var quest=pending(name)
		if quest!="":detail=Notes.USES[quest][3]
		elif name==carried:detail="外兜"
		if detail!="":p.print_ink(u,detail,base+Vector2(365,-1),21,Honey if active or quest==hot and quest!="" else Faint,p.hand,1,1,156)
	var spin="F   看背面" if not prop.verso else "F   看正面"
	p.print_ink(u,spin,Vector2(338,185),23,Honey if TURN.has_point(mouse) else Faint,p.hand,1,1)
	var phrase=data[2 if prop.verso else 1]
	if item=="Ride" and prop.verso and prop.quote!="":phrase=prop.quote
	if item=="Daily" and scope in ["stand","bags","swipe","walkout","camera","goodbye"]:phrase="高二的证，沿用到高三。" if not prop.verso else "去年粘上去的胶，遇热就开。"
	if item=="Note" and scope in ["dub","dub_gate"]:phrase="这句得弹给她听。" if prop.verso else "夹在一块钱一张的歌纸里。"
	if anchoring!="":phrase=anchoring
	var lines=p.wrap_line(phrase,p.hand,31,624.)
	for j in lines.size():p.print_ink(u,lines[j],Vector2(334,259+j*36-16*(lines.size()-1)),31,Milk,p.hand,1,1,637)
	var id=pending(item)
	var todo="放回里兜" if item==carried else "放在外兜"
	if id!="":
		var words=Notes.USES[id]
		if id==hot:todo=verb(id)
		elif pin.get("use")==id:todo="先不去这儿了"
		else:todo="记住"+words[3]+"的位置"
	p.print_ink(u,"E    "+todo,Vector2(337,354),28,Honey if ACT.has_point(mouse) or id!="" else Milk,p.hand,1,1,576)
	p.print_ink(u,"G    图上找",Vector2(-596,352),24,Honey if ROAD.has_point(mouse) else Milk,p.hand,0,1)
	p.print_ink(u,"B    错题本",Vector2(-417,352),24,Honey if BACK.has_point(mouse) else Milk,p.hand,0,1)
	p.print_ink(u,"↑ ↓   换一件     拖动   翻看     空格   换内外兜",Vector2(-601,273),22,Faint,p.narrow,0,1,592)
	u.draw_set_transform(Vector2.ZERO)

# An unpaused glance. Rotating the things in front of us does not change
# which item is saved in the outside pocket. Only Space in I does that.
var peek=""
var remaining=.0
var finger=.0
var direction=0

func skim(g,event):
	if not event is InputEventMouseButton or not event.pressed:return false
	var button=event.button_index
	if button not in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_MIDDLE]:return false
	if mode==0 or not g.can_browse() or g.ui.final or g.focusing or g.visitor.waiting_for(g):return false
	if Notes.day(g) in Notes.FEVER or g.ui.form or g.ui.bike_talk>0.:return false
	ensure(g)
	watch(g)
	if list.is_empty():return false
	if button==MOUSE_BUTTON_MIDDLE:
		if remaining<=0. or not peek in list:return false
		var use=pending(peek)
		var item=peek
		remaining=.0
		if use=="":open(g,item)
		elif hot==use:act(g)
		elif pin.get("use")==use:pin.clear()
		else:
			var note=Notes.USES[use]
			flag(g,at(g,note[2]),note[3],note[2],use)
		return true
	var initial=remaining<=0. or peek not in list
	direction=1 if button==MOUSE_BUTTON_WHEEL_DOWN else -1
	var index=list.find(peek) if not initial else (0 if direction>0 else list.size()-1)
	if not initial:index=posmod(index+direction,list.size())
	peek=list[index]
	finger=.0 if not g.bob else .182
	remaining=3.28
	if initial:g.snd.fx("paper",-23,.927)
	return true

# A little more shade only at the hem, for a bright window or a pale desk.
func shade(u,at,alpha):
	var ink=Color(Letter.SOOT,alpha)
	var end=Color(ink,.0)
	var left=at-Vector2(410,169)
	var span=Vector2(518,285)
	var points=PackedVector2Array([left,left+Vector2(span.x*.63,0.),left+Vector2(span.x,0.),left+span*Vector2(1.,.56),left+span,left+span*Vector2(.7,1.),left+span*Vector2(0.,1.),left+span*Vector2(0.,.53)])
	var center=at-Vector2(108,22)
	var colors=[end,end,end,ink,Color(ink,.12),end,end,end]
	for i in points.size():
		var k=(i+1)%points.size()
		u.draw_polygon(PackedVector2Array([center,points[i],points[k]]),PackedColorArray([ink,colors[i],colors[k]]))

func quick(u,at):
	var d=u.press
	var base=at-Vector2(17,78)
	var i=list.find(peek)
	var fraction=finger/.182 if u.bob else 0.
	var warm=Color(Honey,minf(1.,remaining*4.))
	for j in list.size():
		var off=float(j-i)
		var lift=11.3*(1.-fraction) if j==i else 0.
		var p=base+Vector2(-1.*(list.size()-1-j)*57.,.735*off*off-lift)
		var rad=[.114,-.145,.178,-.077,.184][j%5]+(fraction*.47*direction if j==i else 0.)
		var s=1.18 if i==j else .843
		Hatch.mark(u,list[j],p+Vector2(1,2),Color("241d1ace"),s,rad)
		Hatch.mark(u,list[j],p,warm if j==i else Color(Milk,.717),s,rad)
		if j==i:u.reply.pencil(u,p+Vector2(-18,34),p+Vector2(24,31),warm,1.71)
	var action=pending(peek)
	var left="I    拿近看"
	if action!="":
		var where=Notes.USES[action]
		left="中键    "+(verb(action) if hot==action else ("算了" if action==pin.get("use") else "记住"+where[3]))
	d.print_ink(u,Notes.OBJECT[peek][0],at-Vector2(2,18),30 if u.large else 27,warm,d.hand,2,3,342)
	d.print_ink(u,left,at+Vector2(-2,16),24,Milk,d.hand,2,2,367)

# E and R refer to the same bit of the room. In normal play they share
# the same sightline, and only the thing you could use right here is drawn.
func offer(u):
	if hot=="" or not on_screen or not visible or mode==0 or (remaining>0. and peek in list):return []
	if u.bike_talk>0. or u.form or u.band!="":return []
	if u.action=="" and u.hint_time>0. and u.guide!=Vector2.ZERO and not u.clue_visible():return []
	var use=Notes.USES[hot]
	return [] if verb(hot)==u.action else [use[1],verb(hot)]

func suggest(u,extra,at,px):
	var d=u.press
	var w=minf(d.hand.get_string_size(extra[1],0,-1,px).x,u.size.x*.66)
	var icon=at-Vector2(w*.5+14,px*.38)
	var shade=Color("261d18dc")
	var ink=Honey if u.action=="" else Color(Milk,.9)
	var size=px/38.
	Hatch.mark(u,extra[0],icon+Vector2(1,2),shade,size)
	Hatch.mark(u,extra[0],icon,ink,size)
	d.print_ink(u,"R",at-Vector2(w*.5+56,1),px-1,Honey,d.narrow,1,2)
	d.print_ink(u,extra[1],at+Vector2(34,0),px,ink,d.hand,1,2,w)

func hem(u):
	if not on_screen or not visible or ((list.is_empty() or mode==0) and pin.is_empty()):return
	var looking=remaining>.0 and peek in list
	if mode==2 and hot=="" and pin.is_empty() and not looking:return
	var d=u.press
	var near=hot!=""
	var rise=114. if u.action=="" and u.hint_time>0. and not u.clue_visible() else 0.
	var at=u.size-Vector2(71,53+rise)
	var lower=Color("181213cc")
	var idle=Color(Milk,.955*fade)
	if looking:
		shade(u,at,.78)
		quick(u,at)
	elif not near and mode==1 and not list.is_empty():
		shade(u,at,.48)
		var show=list.slice(0,3)
		var clear=switch_time<=.0
		var begin=at-Vector2(12.,54.)
		for i in show.size():
			var x=begin-Vector2((show.size()-1-i)*44.,[.0,3.,-.3][i])
			var angle=[.124,-.153,.141][i]
			var ink=Color(idle,.825 if i==0 else .611)
			Hatch.mark(u,show[i],x+Vector2(1,2),lower,.824,angle)
			Hatch.mark(u,show[i],x,ink,.834,angle)
		var note="N   身边      I   口袋"
		if not clear:note=item_name+"    ·    I"
		d.print_ink(u,note,at,24+(3 if u.large else 0),idle,d.hand,2,3,364)
	if not pin.is_empty() and not near_ink and not u.clue_visible():
		var pos=Vector2(84,u.size.y-59.-rise)
		var c=Color(Honey,.91)
		var v=Vector2.UP.rotated(-aim)
		var lead=pos+Vector2(-12,-8)
		for s in [-1,1]:
			var a=lead+v*10.
			d.rule(u,a,a-v.rotated(s*.6)*13.,lower,3.9)
			d.rule(u,a,a-v.rotated(s*.6)*13.,c,1.82)
		d.print_ink(u,pin.name,pos+Vector2(13,0),23,c,d.hand,0,2,282)
