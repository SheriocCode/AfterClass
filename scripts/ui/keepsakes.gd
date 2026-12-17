extends RefCounted
# A still life, not a checklist. The photographs, dust marks and handwriting
# are the player's. No picture is synthesized when a slot is absent.
const Ledger=preload("res://scripts/ui/lunch_copy.gd")
const Paper=preload("res://scripts/ui/paper_ink.gd")
const Tracks=preload("res://scripts/audio/score.gd")
const Blue=Color("254566")
const Print=Color("a0412d")
const Sepia=Color("64574a")
const SIZE=Vector2(648,508)
const CENTER=Vector2(332,-8)
const ROT=.041
const LABELS=["翻旧事","错题本","回标题"]
const SHORT=["M","B","R"]
const KEYS=[KEY_M,KEY_B,KEY_R]
const PAIR={
	"正好":["铅笔芯只剩下一小截。","写到那个「好」字，才断。"],
	"上坡":["我把车往路边挪了挪。","她下坡的时候，按了一下铃。"],
	"挂历纸":["那年十二月过得特别快。","十二月的挂历，十五号就撕了。"],
	"后座":["气打得太足了。","过了两天，爸给放掉一点。"]}
const AlbumPrint=preload("res://scripts/ui/album_print.gd")
var still
var panes=preload("res://scripts/ui/sill_print.gd").new()
var pages=[]
var slide=0.
var spin=0.
var age=0.
var front=true
var idle=.0
var zoom=.0
var close_up=false
var loop=[]
var dreamed=[]
var frame_age=.0
var runner=preload("res://scripts/ui/rail_print.gd").new()
var prev=1
var focus=0
var hint=""
var notice=0.
var printing=false
var test_path=false
var last_path=""
var mix=-1
var interval=0.
var state={}
var ink=preload("res://scripts/ui/map_ink.gd").new()
var county=preload("res://scripts/ui/county.gd").new()

func set_table(g):
	if still or DisplayServer.get_name()=="headless":return
	# This set only renders once. Both the classroom that brought us here
	# and the west building may therefore be revisited without moving a camera.
	still=SubViewport.new()
	still.gui_disable_input=true
	still.own_world_3d=true
	still.size=Vector2i(1920,1080)
	still.render_target_update_mode=SubViewport.UPDATE_ONCE
	still.msaa_3d=Viewport.MSAA_2X
	g.add_child(still)
	var desk=g.room.load_set("ReturnDesk06")
	var m=ShaderMaterial.new()
	m.shader=preload("res://shaders/desktop.gdshader")
	m.set_shader_parameter("grain_map",g.room.grain_map)
	for n in desk.find_children("*","MeshInstance3D",true,false):n.material_override=m
	still.add_child(desk)
	var cam=Camera3D.new()
	cam.current=true
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.position=Vector3(0,.63,0)
	cam.rotation.x=-PI*.5
	cam.size=.3915
	cam.far=1.2
	still.add_child(cam)
	var sun=DirectionalLight3D.new()
	sun.light_energy=1.54
	sun.light_color=Color.WHITE
	sun.shadow_enabled=true
	sun.shadow_bias=.039
	sun.shadow_normal_bias=.4
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=.97
	sun.shadow_blur=3.5
	still.add_child(sun)
	sun.look_at(Vector3(-.92,-.84,.69),Vector3.UP)

func add(key,label,date,note,img=null):
	pages.append({"key":key,"label":label,"date":date,"note":note,"texture":img})

func collect(g,reset=true):
	var r=g.read
	var current="" if pages.is_empty() or reset else pages[focus].key
	pages.clear()
	# Use only the small, non-image values here. West negatives that were
	# surrendered must stay gone when we come back from another walk.
	state={"together":r.get("rail_wait",false),"marks":r.get("rail_marks",[]),"fish":r.has("fish"),"both":r.has("byline"),"wish":g.wish}
	var recent=g.afterphoto.photo(r)
	if recent:
		var posted=r.get("recent_to")=="class"
		var left="发完，名字一排排冒出来。" if posted else "这张没发。"
		var right="王杰把这张洗了四十八份。" if posted else "胶卷袋上写着，自己来取。"
		var earlier=r.get("recent_era")==2000
		if earlier:right="明明给相机对过钟。二〇〇六年。"
		add("recent","我回去那天" if not earlier else "窗边还有人坐过","2006.06",[left,right],recent)
	var photo=r.get("class_print")
	if photo is PackedByteArray and photo.size()==540*360*3:
		var back=["王杰让我们拍一张空台子。","等我开了相机，她还站在那儿。"]
		if r.has("returned_signal"):back=["我把相机往左挪了半步。","那天她也往左挪了半步。"]
		add("graduation","毕业照拍完以后","2002.06",back,ImageTexture.create_from_image(Image.create_from_data(540,360,false,Image.FORMAT_RGB8,photo)))
	var summer=preload("res://scripts/play/three_seconds.gd")
	var chosen=r.get("north_cut","")
	var strip=r.get("north_reel",{}).get(chosen,[])
	loop.clear()
	if not strip.is_empty():
		var frame=summer.develop(strip[floori(strip.size()*.527)])
		if frame:
			var note="她说，留给我们。" if r.north_alone else ("那次班会，只有这三秒没声儿。" if r.north_muted else "她说把笑声也留在里面。")
			var label=preload("res://scripts/chapters/atlas_data.gd").summer(r)
			add("river",summer.SUBJECTS[chosen],"2001."+label,[note,"纸套上写着，礼拜天。" if r.has("north_shift") else "纸套上写着，星期四。"],frame)
			# Only the cut chosen at the end of the day can move here. A
			# rewind never brings back the other takes or changes the save.
			for raw in strip:
				var negative=summer.develop(raw)
				if negative:loop.append(negative)
	dreamed.clear()
	for raw in r.get("husk_shot",[]):
		var still=summer.develop(raw)
		if still:dreamed.append(still)
	if dreamed:
		var when=preload("res://scripts/play/keep_watch.gd").watch_time(r.husk_time)
		var aside="欠她两节电池。" if r.get("husk_word")=="next" else "她给我在手背上写了个睛。"
		add("imagined","借来的一夜",when,[aside,"推开院门，还是五点十七。"],dreamed[floori(dreamed.size()/2.)])
	if r.has("husk_to"):
		var printout=preload("res://scripts/world/after_sun.gd").rubbing(r.husk_trace)
		var label=preload("res://scripts/chapters/atlas_data.gd").summer(r)
		var note=["小满把两把籽分开来种。","搬家的时候，两只桃罐头坐一辆车。"] if r.husk_to=="her" else ["我爸拓的是个笊篱。","那张纸背后写的什么，奶奶不让我翻。"]
		add("rubbing","小满画夹里的一张" if r.husk_to=="her" else "奶奶相框里的一张","2001."+label,note,printout)
	if Ledger.real(r):
		state.noon=Ledger.keep(r)
		var label=Ledger.TITLE[Ledger.Work.result(r)]
		add("ledger",label,"2001.05.01",Ledger.post(r))
	var img=g.spring.read_drawing(r.get("charcoal"))
	if not img.is_empty():
		var byline="远陈然满" if state.both else ("筷子" if r.has("stapler") else "一长一短")
		add("sketch",byline,"2000.11",["她拿透明胶粘在窗上，描了一张。","撕的时候带下来一块墙皮。"],ImageTexture.create_from_image(img))
	var film=r.get("west_negative")
	if r.get("west_pin")!=true and film is PackedByteArray and film.size()==702*468:
		add("west","在西楼洗出来的","No. 037",["那天我留了原件。","水池里浮着一层细细的银灰。"],ImageTexture.create_from_image(Image.create_from_data(702,468,false,Image.FORMAT_L8,film)))
	if r.has("rail_story"):
		var tail=g.folio.later(r)
		add("leaves","给你留了一段栏杆","2006.06",tail.slice(1),runner.load_note(g))
	if r.has("rail_wait"):
		add("rail","她跑在前头。" if state.together else "我一个人跑到站。","07",["隔着一层车窗玻璃，","我等了她一站地。" if state.together else "我看着她在一个路口停了一下。"])
	var quote=g.ui.replay.picked
	if g.ui.replay.safe_quote(quote):
		add("quote","抄在票上的一句话","07",["这句我倒回去听过。","原来过了这么久，我连停顿都记得。"],quote.duplicate())
	ink.reset()
	state.way=r.get("pouch_way",[])
	if not r.get("map_marks",[]).is_empty() or not state.way.is_empty():
		ink.prepare(g,r)
		county.place=-1
		county.inked.resize(county.PLACES.size())
		county.inked.fill(true)
		var note=ink.on_back(county) if not ink.marks.is_empty() else ["县中站。她在我的线边上描了一趟。","我上了车，才想起来该往后窗看。"]
		add("county","同学录的最后一页","2000 — 2006",note)
	if panes.load_print(g):add("sill","敲两下，等一等" if panes.pinned else "起雾的玻璃","2006.06",panes.reverse())
	add("ticket","夹在桌缝里的车票","伍角",["她画的坡就这么一点儿长。","推着车走，得走二十分钟。"])
	if reset:
		front=true
		age=0.
		slide=0.
		spin=0.
		notice=.0
		interval=.0
		printing=false
		idle=0.
		frame_age=0.
		close_up=false
		zoom=0.
		test_path=g.testing or "--photos" in OS.get_cmdline_user_args()
		set_table(g)
	mix=g.read.get("frequency",-1)
	if not mix is int or mix<0 or mix>5:mix=-1
	focus=0
	for j in pages.size():
		if pages[j].key==current:focus=j

func step(dt):
	age+=dt
	if printing:return
	idle+=dt
	if close_up and front:frame_age+=dt
	if leaf_open():runner.step(dt)
	zoom=move_toward(zoom,1. if close_up else .0,dt*3.84)
	notice=maxf(0.,notice-dt)
	interval=maxf(0.,interval-dt)
	slide=maxf(0.,slide-dt*3.1)
	spin=maxf(0.,spin-dt*2.53)

func card_pose(u):
	var enter=exp(-age*5.5)
	var s=smoothstep(0.,1.,zoom)
	var p=CENTER.lerp(Vector2(0,-25),s)
	var start=p+Vector2(162.*slide*slide*prev,50.*slide*slide+176.*enter)
	var w=.046+.954*absf(cos(PI*spin))
	return Transform2D(ROT*(1.-s)-.125*slide*prev-.1*enter,Vector2(w,1.+.037*sin(PI*spin))*(1.+s*.393),0.,u.size*.5+start)

func command(u,i):
	var at=u.size*.5
	var left=[-652.,-474.,-296.]
	if i==3 or (i==7 and not close_up and front) or (i in [4,5] and pages.size()<2):return Rect2()
	if i in [4,5,6,7,9]:
		var j=4 if i==9 else i-4
		var v=Vector2([37.,193.,286.,585.,441.][j],299.)
		if close_up:v+=Vector2(-365.,49.)
		return Rect2(at+v,Vector2([61.,61.,129.,126.,131.][j],64.))
	if i==8:return Rect2(at+Vector2(-652.,-374.),Vector2(331.,58.))
	return Rect2(at+Vector2(left[i],300.),Vector2([158.,158.,158.][i],62.))

func mist_open():return close_up and front and not pages.is_empty() and pages[focus].key=="sill"

func leaf_open():return close_up and front and not pages.is_empty() and pages[focus].key=="leaves"

func toggle(g):
	if pages.is_empty():return
	panes.restore()
	close_up=not close_up
	runner.reset()
	frame_age=.0
	g.snd.fx("slide",-14,1.02 if close_up else .86)

func behind(g):
	front=not front
	runner.reset()
	frame_age=.0
	spin=1.
	slide=0.
	panes.restore()
	g.snd.fx("paper",-13,1.19 if front else .935)

func turn(g,by):
	front=true
	spin=.0
	prev=by
	slide=1.
	frame_age=.0
	panes.restore()
	focus=posmod(focus+by,pages.size())
	runner.reset()
	g.snd.fx("paper",-12,1.14 if by>0 else .84)

func event(g,e,k,click):
	var u=g.ui
	if printing:return -1
	if k or click or (e is InputEventMouseMotion and e.relative.length()>.75):idle=.0
	if click:
		if command(u,9).has_point(e.position):
			toggle(g)
			return -1
		for i in range(4 if close_up else 0,8 if close_up or not u.can_return else 9):
			if command(u,i).has_point(e.position):
				if i<KEYS.size():return KEYS[i]
				k=[KEY_LEFT,KEY_RIGHT,KEY_F,KEY_P,KEY_BACKSPACE][i-4]
		if k==0 and mist_open():
			var at=panes.click(card_pose(u).affine_inverse()*e.position)
			if at>=0:k=KEY_UP if at==0 else KEY_DOWN
		if k==0 and Rect2(-SIZE*.5,SIZE).has_point(card_pose(u).affine_inverse()*e.position):k=KEY_F
	if k==KEY_Z or (close_up and k==KEY_ESCAPE):
		toggle(g)
		return -1
	if e is InputEventMouseButton and e.pressed:
		idle=.0
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:k=KEY_LEFT
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:k=KEY_RIGHT
		if e.button_index==MOUSE_BUTTON_RIGHT:k=KEY_F
	if mist_open() and k in [KEY_SPACE,KEY_UP,KEY_DOWN]:
		panes.turn(g,k)
		return -1
	if leaf_open() and k in [KEY_SPACE,KEY_UP,KEY_DOWN]:
		runner.adjust(k)
		return -1
	if k in [KEY_RIGHT,KEY_D,KEY_DOWN,KEY_E,KEY_SPACE,KEY_ENTER,KEY_LEFT,KEY_UP,KEY_A]:
		if pages.is_empty():return -1
		if pages.size()==1:
			behind(g)
			return -1
		turn(g,-1 if k in [KEY_LEFT,KEY_UP,KEY_A] else 1)
		return -1
	if k==KEY_F:
		behind(g)
		return -1
	if k==KEY_P:
		if interval<=0.:develop(g)
		return -1
	return k

func develop(g):
	if DisplayServer.get_name()=="headless":return
	printing=true
	zoom=1. if close_up else .0
	slide=0.
	spin=0.
	age=maxf(age,2.)
	interval=.72
	g.ui.queue_redraw()
	await RenderingServer.frame_post_draw
	# Save the composition without its controls. Test runs write to the
	# working directory and never touch the player's keepsakes.
	var shot=g.get_viewport().get_texture().get_image()
	last_path=AlbumPrint.print_page(shot,"放学以后",test_path)
	var ok=last_path!=""
	hint="洗好了，放进相册了。" if ok else "没能写入相册，可以再试一次。"
	notice=4.
	printing=false
	g.snd.fx("note" if ok else "tick",-15,.974)

func paper(u,w,h,c,stamp=false):
	var r=Rect2(-w*.5,-h*.5,w,h)
	u.draw_rect(r,c)
	u.draw_texture_rect(u.grain,r,false,Color(.75,.61,.415,.079 if not stamp else .125))
	u.draw_line(r.position,Vector2(r.end.x,r.position.y),Color("fff8e0c2"),1.52,true)
	u.draw_line(r.end,Vector2(r.position.x,r.end.y),Color("6f492a92"),1.3,true)

func stack(u):
	var center=u.size*.5
	var p=u.press
	if pages.size()<1:return
	var mouse=u.get_local_mouse_position()
	var at=center+CENTER
	var height=exp(-age*5.5)*169.
	for i in range(mini(3,pages.size()) if zoom<.6 else 0,0,-1):
		var v=at+Vector2(-12.+i*7.,i*3.+height)+Vector2(13,5)
		var tr=Transform2D(-.167+i*.078,v)
		u.draw_set_transform_matrix(tr)
		for j in 4:
			var rect=Rect2(-SIZE*.5+Vector2(-2.6*j,1.5*j),SIZE).grow(1.52*j)
			u.draw_rect(rect,Color(.014,.021,.021,.127))
		paper(u,SIZE.x,SIZE.y,Color("b1a487") if i%2==0 else Color("cfbc96"))
		u.draw_rect(Rect2(-300,-234,600,399),Color("49534e"))
	var tr=card_pose(u)
	u.draw_set_transform_matrix(tr)
	for j in 5:
		u.draw_rect(Rect2(-SIZE*.5+Vector2(-1.49*j,2.29*j),SIZE).grow(j*.93),Color(.054,.036,.025,.086))
	var page=pages[focus]
	if front!=(spin>.5):front_side(u,page)
	else:back_side(u,page)
	# A narrow penumbra on the edge of the print shares the same light
	# direction as the muntin in the desk shader.
	var sheet=PackedVector2Array([Vector2(-324,254),Vector2(-324,-254),Vector2(324,-254),Vector2(324,254)])
	var shade=PackedColorArray()
	for v in sheet:
		var q=tr*v-center
		var light=1.-smoothstep(.0,1.,zoom)
		var k=clampf((q.x+q.y*.74-131.)*.00024,0.,.19)
		shade.append(Color(.066,.107,.109,(.044+k)*light+.021))
	u.draw_polygon(sheet,shade)
	if not printing and idle<4. and spin<=0. and slide<=0. and Rect2(-SIZE*.5,SIZE).has_point(tr.affine_inverse()*mouse):
		u.draw_colored_polygon(PackedVector2Array([Vector2(292,254),Vector2(324,222),Vector2(324,254)]),Color("b49f75"))
		u.draw_colored_polygon(PackedVector2Array([Vector2(292,254),Vector2(289,215),Vector2(324,222)]),Color("f9e8bf"))
	u.draw_set_transform(Vector2.ZERO)

func foldout(u):
	# Same paths, same scale for each mark, rendered directly on the desk.
	# Nothing from a different slot is composited into the keepsake.
	var tr=card_pose(u)
	var board=Rect2(-298,-227,596,397)
	u.draw_rect(board,Color("22343a"))
	u.draw_texture_rect(u.grain,board,false,Color(.86,.74,.63,.105))
	u.draw_set_transform_matrix(tr*Transform2D(.0,Vector2(.574,.574),.0,Vector2(-288,-250)))
	county.runnel(u,.0)
	county.outline(u,u.atlas)
	county.details(u,{"time":.0,"now":{} if ink.cut.is_empty() else {"eve_paper":true}})
	if not state.way.is_empty():county.Way.trace(u,state.way)
	ink.draw(u,Vector2.ZERO)
	for place in county.PLACES:
		var pt=place[2]
		u.draw_circle(pt,4.7,county.WINDOW,true,-1,true)
		u.press.print_ink(u,place[0],pt+place[3],30,county.CHALK,u.press.hand,1,3)
	u.draw_set_transform_matrix(tr)
	u.draw_rect(board,Color("655545aa"),false,1.23,true)
	Paper.tape(u,Vector2(-215,-228),120.,-.075)

func front_side(u,page):
	var d=u.press
	paper(u,SIZE.x,SIZE.y,Color("e6dcc0") if page.key=="sketch" else Color("ede5cf"))
	if page.key=="ledger":
		d.print_ink(u,"小 饭 桌     ·     午 后",Vector2(-283,-184),26,Print,d.hand)
		d.print_ink(u,"值班   吴秋兰",Vector2(284,-185),22,Sepia,d.hand,2)
		d.rule(u,Vector2(-285,-165),Vector2(282,-167),Color(Print,.76),1.6)
		d.rule(u,Vector2(-278,165),Vector2(284,161),Color(Print,.66),1.)
		d.rule(u,Vector2(-279,170),Vector2(283,166),Color(Print,.56),1.)
		Ledger.draw(u,state.noon)
	elif page.key=="rubbing":
		u.draw_texture_rect(page.texture,Rect2(-211,-231,418,418),false)
		d.print_ink(u,"陈",Vector2(233,89),27,Blue,d.hand)
		d.print_ink(u,"小",Vector2(235,125),28,Blue,d.hand)
		d.print_ink(u,"满",Vector2(232,161),28,Blue,d.hand)
		d.rule(u,Vector2(216,75),Vector2(215,162),Color(Blue,.235),1.27)
	elif page.key=="county":foldout(u)
	elif page.key=="sill":panes.draw(u)
	elif page.key=="quote":
		u.replay.ticket(u,page.texture,597.)
	elif page.key in ["rail","ticket"]:draw_art(u,page)
	else:
		var img=page.texture
		if page.key=="imagined" and close_up and not dreamed.is_empty():
			img=dreamed[floori(frame_age*5.)%dreamed.size()]
		if page.key=="river" and close_up and not loop.is_empty():
			img=loop[floori(frame_age*5.)%loop.size()]
		var w=597.
		var h=w*img.get_height()/img.get_width()
		var r=Rect2(-w*.5,-31.-h*.5,w,h)
		var tint=Color("f7eee2") if page.key!="west" else Color("f4e8cf")
		if page.key=="sketch":tint=Color("c0b69a")
		u.draw_texture_rect(img,r,false,tint)
		if page.key=="sketch":
			if state.both:preload("res://scripts/world/pen_marks.gd").byline(u,r.position,r.size.x/768.,2)
		else:
			u.draw_texture_rect(u.grain,r,false,Color(.79,.72,.535,.086))
			u.draw_rect(r,Color("6555458f"),false,1.24,true)
			if page.key=="recent":
				d.rule(u,Vector2(-297,-220),Vector2(296,-220),Color("aa9972"),1.)
				d.rule(u,Vector2(-296,162),Vector2(297,162),Color("aa9972"),1.)
	d.print_ink(u,page.label,Vector2(-282,222),28,Blue,d.hand,0,0,437)
	d.print_ink(u,page.date,Vector2(277,220),23,Sepia,d.mono if not page.key=="ticket" else d.hand,2)
	if page.key=="sketch" and not state.both:
		d.rule(u,Vector2(143,220),Vector2(178,222),Blue,3.)
		d.rule(u,Vector2(171,213),Vector2(183,215),Blue,2.7)
	if page.key in ["rail","ticket"]:
		Paper.tape(u,Vector2(-208,-233),142.,-.077)

func back_side(u,page):
	var d=u.press
	paper(u,SIZE.x,SIZE.y,Color("ddcfac"),true)
	for i in 6:
		u.draw_rect(Rect2(-271+i*37,-198,30,34),Color(Print,.737),false,1.5,true)
		d.print_ink(u,"003037"[i],Vector2(-256+i*37,-171),23,Blue,d.hand,1)
	var seal=Vector2(208,-146)
	u.draw_arc(seal,58,0,TAU,57,Sepia,1.43,true)
	u.draw_arc(seal,52,0,TAU,57,Sepia,1.28,true)
	for y in [-16,15]:
		d.rule(u,seal+Vector2(-49,y),seal+Vector2(49,y),Sepia,1.3)
	d.print_ink(u,"县 城",seal-Vector2(0,24),19,Sepia,d.header,1)
	d.print_ink(u,"2006.6",seal+Vector2(0,7),19,Sepia,d.mono,1)
	d.print_ink(u,"县 局",seal+Vector2(0,39),19,Sepia,d.header,1)
	for i in 5:
		var path=PackedVector2Array()
		for j in 64:
			var t=j/63.
			path.append(seal+Vector2(-153+143*t,-22+i*11+5.*cos(t*11.)))
		u.draw_polyline(path,Color(Sepia,.507),1.24,true)
	d.print_ink(u,"收   县第一中学    窗边第三排",Vector2(-269,-82),25,Sepia,d.hand)
	for i in 3:d.rule(u,Vector2(-272,9+76*i),Vector2(279,9+76*i),Color("afa180"),1.28)
	for i in 2:d.print_ink(u,page.note[i],Vector2(-242+i*18,-6+i*76),31,Blue,d.hand,0,0,496.)
	d.print_ink(u,"远   然",Vector2(104,147),27,Blue,d.hand)
	d.print_ink(u,"放 学 以 后",Vector2(-272,219),18,Print,d.header)
	d.print_ink(u,"%02d  /  %02d"%[focus+1,pages.size()],Vector2(259,218),19,Sepia,d.mono,2)

func trace(u,coords,c,w=2.):
	var points=PackedVector2Array()
	for i in range(0,coords.size(),2):points.append(Vector2(coords[i],coords[i+1]))
	u.draw_polyline(points,c,w,true)

func child(u,p,c,red,near=true):
	var satchel=Color("a8462c") if red else Color("c28846")
	u.draw_circle(p+Vector2(6,-88),11.5,c,true,-1.,true)
	if red:
		u.draw_circle(p+Vector2(-3,-91),6.1,c,true,-1.,true)
		u.draw_circle(p+Vector2(-7,-85),5.1,c,true,-1.,true)
	u.draw_colored_polygon(PackedVector2Array([p+Vector2(-5,-78),p+Vector2(11,-80),p+Vector2(13,-41),p+Vector2(-13,-39)]),c)
	var foot=p+Vector2(-4,-38)
	u.draw_polyline(PackedVector2Array([foot,foot+Vector2(-3,18),p+Vector2(-21,-1),p+Vector2(-14,2)]),c,7.4,true)
	u.draw_polyline(PackedVector2Array([foot,foot+Vector2(13,16),p+Vector2(15,-3),p+Vector2(23,-3)]),c,7.4,true)
	u.draw_polyline(PackedVector2Array([p+Vector2(-6,-71),p+Vector2(-11,-51)]),satchel,14.7,true)
	u.draw_line(p+Vector2(-16,-64),p+Vector2(-3,-61),Color("eec676"),1.7,true)
	if near:u.draw_polyline(PackedVector2Array([p+Vector2(8,-74),p+Vector2(14,-60),p+Vector2(40,-57)]),c,6.4,true)
	else:u.draw_polyline(PackedVector2Array([p+Vector2(7,-72),p+Vector2(13,-51),p+Vector2(10,-36)]),c,6.1,true)

func draw_art(u,page):
	var d=u.press
	var dark=Color("223e43")
	var muted=Color("657a70")
	var ochre=Color("d99551")
	var cream=Color("edd5a4")
	var here=page.key=="rail"
	u.draw_rect(Rect2(-298,-220,596,394),cream)
	u.draw_circle(Vector2(136,-90),87.,Color("c55339"),true,-1.,true)
	for i in 3:
		d.rule(u,Vector2(119+i*28,-97-i*16),Vector2(266-i*12,-97-i*16),Color(cream,.67),1.+i)
	for i in 4:
		var v=Vector2(-6.,-126.)+Vector2(i*25.,sin(i*6.93)*24.)
		u.draw_polyline(PackedVector2Array([v-Vector2(8.,3.),v,v+Vector2(7.,-5.)]),muted,2.2,true)
	for j in 2:
		var pts=PackedVector2Array([Vector2(-298,144)])
		for i in 72:
			var x=-298.+i*596./71.
			pts.append(Vector2(x,-32+j*46+sin(i*.156+j*3.92)*26.+9.*sin(i*.667+j*14)+sin(x*.7)*4.))
		pts.append(Vector2(298,144))
		u.draw_colored_polygon(pts,Color("b5a074" if j==0 else "87997d"))
	# Towers, a clock and an aerial. The rest is a cheap two-ink street print.
	var rng=RandomNumberGenerator.new()
	rng.seed=722
	for i in range(7):
		var x=-294+i*84
		var y=rng.randf_range(-60.,18.)
		if i==1:y-=23.
		u.draw_rect(Rect2(x,y,81.,132-y),muted)
		d.rule(u,Vector2(x-2.,y),Vector2(x+83.,y),muted,5.)
		for j in 3:
			for k in 6:u.draw_rect(Rect2(x+6.+12.*k,y+9.+j*15.,7.4,9.7),cream if not rng.randi()%4 else Color("96a18b"))
		if i%3==2:
			d.rule(u,Vector2(x+47.,y),Vector2(x+47.,y-42),muted,2.)
			for j in 2:d.rule(u,Vector2(x+39.,y-31.+j*6.),Vector2(x+57.,y-31.+j*6.),muted,1.4)
	for x in [-257.,-222.,-182.,194.,210.,246.,265.]:
		var top=rng.randf_range(-113.,-21.)
		d.rule(u,Vector2(x,123),Vector2(x,top+8.),dark,4.)
		for j in 10:
			u.draw_circle(Vector2(x+rng.randf_range(-2,2),top+j*12),5.+sin(PI*j/10.)*9.,dark,true,-1.,true)
	if here:
		u.draw_rect(Rect2(-298,96,596,78),dark)
		for j in 38:d.rule(u,Vector2(-289+15.65*j,95),Vector2(-289+15.65*j,151),cream,4.)
		d.rule(u,Vector2(-298,95),Vector2(298,95),dark,9.)
		for x in state.marks:
			var v=Vector2(lerpf(-239.,201.,clampf(x/68.4,0.,1.)),146.)
			u.draw_arc(v,12.6,PI,TAU,12,ochre,2.36,true)
		child(u,Vector2(59,91),dark,false,false)
		child(u,Vector2(136 if state.together else -136,67.),dark,true,false)
	else:
		u.draw_colored_polygon(PackedVector2Array([Vector2(-298,133),Vector2(298,60),Vector2(298,174),Vector2(-298,174)]),dark)
		d.rule(u,Vector2(-298,133),Vector2(298,60),cream,3.5)
		child(u,Vector2(-123,107),dark,true,false)
		child(u,Vector2(-41,97),dark,false)
		for pt in [Vector2(17,71),Vector2(87,62)]:
			for j in 8:d.rule(u,pt,pt+Vector2.from_angle(j*PI*.25)*18.,dark,.87)
			u.draw_circle(pt,19.9,dark,false,3.23,true)
		trace(u,[17,71,34,38,51,68,17,71,31,69,36,40,71,36,51,68,36,37],dark,3.24)
		trace(u,[87,62,69,28,62,24,69,23],dark,3.2)
		trace(u,[25,37,42,35],dark,4.5)
		trace(u,[-3,40,22,38,34,41],dark,3.2)
		if state.fish:
			d.print_ink(u,"九 点",Vector2(-247,-149),30,Blue,d.hand)
			trace(u,[-154,-154,-140,-163,-122,-154,-139,-146,-152,-154,-163,-148,-163,-162,-154,-154],Blue,2.5)
			u.draw_circle(Vector2(-133,-155),2.,Blue)
		else:
			d.print_ink(u,"等 我",Vector2(-251,-151),32,Blue,d.hand)
			d.print_ink(u,"好",Vector2(-168,-139),22,Print,d.hand)
	u.draw_texture_rect(u.grain,Rect2(-298,-220,596,394),false,Color(.81,.727,.56,.118))

func commands(u):
	var d=u.press
	var m=u.size*.5
	var mouse=u.get_local_mouse_position()
	var intensity=1.-smoothstep(3.8,5.6,idle)
	var faint=Color(d.PENCIL,intensity)
	var milk=Color(d.MILK,intensity)
	var gold=Color(d.WHEAT,intensity)
	if notice>0.:d.print_ink(u,hint,m+Vector2(-580,67) if close_up else m+Vector2(356,-341),23,d.CHALK,d.hand,1,2,334 if close_up else 605)
	if intensity<=.0:return
	if mist_open():d.print_ink(u,"↑   家那边        ↓   同桌        空格   回到原来那一张",m+Vector2(0,-398),23,milk,d.hand,1,2)
	if leaf_open():d.print_ink(u,("空格  停一停" if runner.playing else "空格  接着翻")+"       ↑ ↓  一张张看",m+Vector2(0,-398),23,milk,d.hand,1,2)
	if not close_up:
		if u.can_return:
			var hover=command(u,8).has_point(mouse)
			d.print_ink(u,"退格   回到刚才的位置",m+Vector2(-645,-333),23,gold if hover else faint,d.hand,0,1)
		for i in LABELS.size():
			var r=command(u,i)
			var hover=r.has_point(mouse)
			var pos=r.position+Vector2(8,40)
			var width=d.print_ink(u,LABELS[i],pos,25,gold if hover else milk,d.hand,0,1)
			if hover:u.reply.pencil(u,pos+Vector2(0,7),pos+Vector2(width,5),gold,1.76)
			d.print_ink(u,SHORT[i],pos+Vector2(width+12,-2),20,gold if hover else faint,d.narrow,0,1)
	if pages.size()>1:
		d.print_ink(u,"%02d / %02d"%[focus+1,pages.size()],command(u,4).get_center().lerp(command(u,5).get_center(),.5)+Vector2(0,8),22,faint,d.narrow,1,1)
	for i in range(0 if pages.size()>1 else 2,5):
		var r=command(u,9 if i==4 else 4+i)
		if not r.has_area():continue
		var hot=r.has_point(mouse)
		var c=gold if hot else milk
		if i<2:
			var v=r.get_center()
			var x=1. if i==0 else -1.
			var a=v-Vector2(x*16.,0.)
			u.reply.pencil(u,a,v+Vector2(x*16.,0.),c,1.66)
			u.draw_polyline(PackedVector2Array([a+Vector2(x*11.,-8.),a,a+Vector2(x*12.,9.)]),c,1.74,true)
		else:
			var label=[("翻过来" if front else "看正面"),"洗一张",("放下" if close_up else "凑近看")][i-2]
			var pos=r.position+Vector2(6,40)
			var k=["F","P","Z"][i-2]
			d.print_ink(u,k,pos,21,gold if hot else faint,d.narrow,0,1)
			var width=d.print_ink(u,label,pos+Vector2(23,0),24,c,d.hand,0,2)
			if hot:u.reply.pencil(u,pos+Vector2(23,8),pos+Vector2(23+width,6),gold)

func draw(u):
	var m=u.size*.5
	var d=u.press
	var full=Rect2(Vector2.ZERO,u.size)
	if still:
		var cover=Vector2(1600,900)*maxf(u.size.x/1600.,u.size.y/900.)
		u.draw_texture_rect(still.get_texture(),Rect2(m-cover*.5,cover),false,Color("e8ebe9"))
	else:u.draw_rect(full,Color(d.SOOT))
	u.draw_texture_rect(d.shadow,full,false)
	u.draw_texture_rect(u.grad,Rect2(0,u.size.y*.706,u.size.x,u.size.y*.295),false,Color(1,1,1,.76))
	if zoom<1.:
		var left=m+Vector2(-641,-17)
		var a=1.-smoothstep(.0,.64,zoom)
		var ivory=Color(d.MILK,a)
		var light=Color(d.PENCIL,a)
		var gold=Color(d.WHEAT,a)
		d.masthead(u,left+Vector2(-8,-206),1.024,ivory)
		d.print_ink(u,"二 〇 〇 六 年     ·     六 月",left+Vector2(0,-270),22,light,d.hand,0,1)
		d.print_ink(u,u.epilogue,left+Vector2(0,-14),45,gold,d.hand,0,2)
		var stanza=PAIR.get(u.epilogue,PAIR["正好"])
		for i in stanza.size():d.print_ink(u,stanza[i],left+Vector2(2,56+i*47),31 if u.large else 29,ivory,d.hand,0,2,558)
		if u.postscript!="":
			var count=0
			for s in u.postscript.replace("。","。|").split("|",false):
				d.print_ink(u,s,left+Vector2(2,165+count*35),27 if u.large else 25,light,d.hand,0,2,559)
				count+=1
		if mix!=-1:d.print_ink(u,"散场曲    《"+Tracks.TITLES[mix]+"》",left+Vector2(2,260),22,gold,d.hand,0,1)
	if zoom>0.:u.draw_rect(full,Color(d.SOOT,.687*zoom))
	stack(u)
	if not printing:
		commands(u)
		if age<.72:u.draw_rect(full,Color(d.SOOT,1.-smoothstep(0.,.72,age)))
