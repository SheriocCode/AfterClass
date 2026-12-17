extends RefCounted
# The route owns a separate set of regular bookmarks. Moving on this map
# carries the latest memories forward. M retains its guest-preview semantics.
const Corners=preload("res://scripts/chapters/paper_corners.gd")
const Route=preload("res://scripts/chapters/byway.gd")
const Book=preload("res://scripts/bookmarks.gd")
const Reply=preload("res://scripts/chapters/spring_reply.gd")
const Sketch=preload("res://scripts/ui/river_ink.gd")
const DAYS=["northyard","snowcut","yardmeal","village","apricot","hill","oldfair","longstreet","backhill","homebus","halfstorey","moonoven","studio","peachyard","dorm"]
const TITLE=["雪院","剪窗花","旺火","河湾桥","后院菜地","庙坡","过会","镇上","后山","回程","二楼半","搭一炉","照相馆","小满家","三〇六"]
const CLUE=[
	"门口支着口热锅。推门之前，先跟妹妹在雪里玩一会儿。",
	"窗户上的鱼，还缺一片尾巴。有人从很远的地方打来电话。",
	"煤块的尖儿冒火星。爷爷说，站高一点就能看见。",
	"七月，跟小满借了台摄像机。先去哪儿，过桥再说。",
	"牵牛花那边是菜地。两架豆角中间，铁门后头还有一座山。",
	"坐在长凳上，挑三秒给别人看。也可以谁都不给。",
	"桥洞里喊奶奶。猜猜看，有几个人要答应你。",
	"诊所的凉鞋通着小溪。豆腐坊的红钟，通着小满的早晨。",
	"记得是十月。爸爸的三轮一颠，小时候的事全跑出来了。",
	"再去院里坐一小会儿。回县城的班车停在桥对面。",
	"元旦，去小满姥姥家吃冻梨。她说，二楼半还有一家。",
	"八月十四，最后一炉。小满说，一定要给她留两块糊边。",
	"回县城还机器。王杰问，谁肯替他坐到蓝布底下？",
	"小满在葡萄架底下喊我。她家窗台上摊着暑假作业。",
	"晚自习下雨，田昊叫住我。三楼有电影，带糖了吗？"]
# Cover zero keeps the 0.8 preview prefix. Switching a cover only looks
# at a different book. No page is opened for writing until the player goes.
const SUFFIX=["bei_","bei_red_"]
const BINDINGS=["蓝皮本","红皮本"]
const COVER=Rect2(523.,14.,405.,76.)
const FLAP=Rect2(69.,721.,438.,72.)
const BUTTON=Rect2(1036.,632.,335.,83.)
const AGAIN=Rect2(453.,719.,234.,65.)
const CALL=Rect2(690.,719.,168.,68.)
const OUT=Rect2(1151.,723.,254.,68.)
const NEXT_VISIT=Rect2(866.,11.,504.,63.)
const MORE_VISITS=Rect2(675.,11.,183.,63.)
const PAGE=Rect2(1107.,26.,291.,76.)
const EXTRA=Rect2(937.,22.,164.,69.)
const STUB=Rect2(86.,4.,325.,76.)
const CORNER=Rect2(860.,718.,157.,69.)
const SIDES=Rect2(52.,641.,214.,69.)
var messages=[]
var message=-1
var expected={}
var corners=[]
var fold=-1
var doors=[]
var door=0
var sketch=Sketch.new()
var active=false
var opened=false
var tail=false
var last=""
var stand=-1
var idx=0
var story=Route.new()
var letters=false
var t=.0
var swapped=false
var memory={}
var resume={}
var pages=[]
var shadow=""
var stock=""
var binding=0
var cover=0
var stem=""
var pile=[[],[]]
var primary={}
var main_page=""
var viewing=false
var chosen=""
var leaf_before=""
var bookmarks={}
var preferred={}
var recent=""

static func shortcut(i):
	if DAYS[i]=="halfstorey":return "L"
	if DAYS[i]=="studio":return "K"
	if DAYS[i]=="peachyard":return "T"
	if DAYS[i]=="dorm":return "G"
	if DAYS[i]=="moonoven":return "Y"
	return str((i+1)%10)

static func parent(id):
	for place in Corners.BACK:
		if id in Corners.BACK[place]:return DAYS.find(place)
	return DAYS.find(id)

func book_for(g):
	return g.origin.saves if is_instance_valid(g.origin) and not g.ui.home.active else g.saves

func visit(g,id):
	if not active or id not in Route.ENTRIES:return
	if not g.read.has("lane_visits"):g.read.lane_visits=[]
	if id not in g.read.lane_visits:g.read.lane_visits.append(id)

func shelf(g):
	stem=g.saves.prefix.trim_suffix(SUFFIX[binding]) if active else g.saves.prefix
	pile=[[],[]]
	for i in SUFFIX.size():
		var book=Book.new()
		book.prefix=stem+SUFFIX[i]
		for id in Route.ENTRIES:
			var brief=book.read_page(id,true)
			if brief:pile[i].append({"time":brief.time,"id":id})
		pile[i].sort_custom(func(a,b):return a.time>b.time)
	if active:cover=binding
	elif pile[1].is_empty():cover=0
	elif pile[0].is_empty():cover=1
	else:cover=1 if pile[1][0].time>pile[0][0].time else 0

func using_current():
	return active and cover==binding

func change_cover(g):
	# Keep a separate place in each book, even when one has no leaves yet.
	var leaf=sketch.current_leaf() if letters else ""
	if letters:bookmarks[cover]=sketch.bookmark()
	cover=1-cover
	collect(g)
	sketch.load_notes(memory,bookmarks.get(cover,leaf),tail)
	g.ui.journal.rustle()

func collect(g):
	pages.clear()
	memory={}
	resume={}
	shadow=""
	if using_current():
		stock=g.saves.prefix
		memory=g.read
		last=g.phase
		pages=g.saves.pages.duplicate()
		for id in g.saves.written:
			if not pages.any(func(page):return page.id==id):pages.append({"id":id})
	else:
		var saved=Book.new()
		stock=stem+SUFFIX[cover]
		saved.prefix=stock
		pages=pile[cover].duplicate(true)
		last=""
		for page in pages:
			var data=saved.read_page(page.id)
			if data.is_empty():continue
			resume=data
			memory=data.read
			last=data.id
			if saved.recovered:shadow="从上一份书签接上"
			break
	stand=parent(last)
	idx=maxi(0,stand)
	if (tail and using_current()) or (not using_current() and memory.get("lane_round",false) and last=="homebus"):
		idx=DAYS.size()-1
		for i in DAYS.size():
			if not DAYS[i] in memory.get("lane_visits",[]):
				idx=i
				break
		# No missing earlier visit is hidden by a later invitation.
		if last=="homebus" and memory.get("lane_round",false) and not memory.has("batch_for") and idx>=DAYS.find("halfstorey"):
			idx=DAYS.find("moonoven")
		elif last=="moonoven" and memory.has("batch_for") and not memory.has("loft_exit"):
			idx=DAYS.find("halfstorey")
	messages=Route.Words.waiting(memory)
	corners=Corners.all(memory)
	pick_doors()

func pick_doors():
	message=-1
	fold=-1
	doors=Corners.doors(memory,DAYS[idx],last)
	door=maxi(0,doors.find(last)) if idx==stand else 0

func where():
	if message>=0:return messages[message].entry
	return corners[fold].entry if fold>=0 else doors[door]

func street():
	if message>=0:return Route.Words.WORDS[messages[message].id][1]
	if fold>=0:return Corners.WORDS[corners[fold].id]
	return Corners.CLUE.get(where(),CLUE[idx])

func folded(i):
	return corners.any(func(note):return parent(note.entry)==i)

func choose_door(g,by):
	message=-1
	fold=-1
	door=posmod(door+by,doors.size())
	g.ui.journal.rustle()

# Start with the selected street. We only move the map cursor here.
# No remote interaction, unlock or save can happen from reading a note.
func next_message(g,by):
	if messages.is_empty():return
	if message>=0 and messages.size()==1:
		message=-1
		g.ui.journal.rustle()
		return
	var i=posmod(message+by,messages.size())
	if message<0:
		i=messages.find_custom(func(m):return m.entry==where())
		if i<0:i=messages.find_custom(func(m):return parent(m.entry)==idx)
		if i<0:i=0 if by>0 else messages.size()-1
	var entry=messages[i].entry
	idx=parent(entry)
	pick_doors()
	door=maxi(0,doors.find(entry))
	message=i
	g.ui.journal.rustle()

func arrive(g,id):
	recent=id
	if Route.Words.answer(g,id,expected):expected={}

func follow_fold(g,by=1,only=-1):
	if corners.is_empty():return
	if only<0 and corners.size()==1 and fold==0:
		fold=-1
		g.ui.journal.rustle()
		return
	var start=fold
	if start<0:
		var first=corners.find_custom(func(p):return p.entry==where())
		if first==-1:first=corners.find_custom(func(p):return parent(p.entry)==idx)
		if first==-1:first=0 if by>0 else corners.size()-1
		start=first-by
	for n in corners.size():
		var at=posmod(start+by*(n+1),corners.size())
		var to=parent(corners[at].entry)
		if only>=0 and only!=to:continue
		idx=to
		pick_doors()
		door=maxi(0,doors.find(corners[at].entry))
		fold=at
		g.ui.journal.rustle()
		return

# A loose sheet beside the two stitched books. It has no write prefix,
# cannot change the active book and is never passed to travel().
func collect_primary(g):
	primary={}
	viewing=false
	main_page=""
	leaf_before=""
	var parent_game=g.origin if is_instance_valid(g.origin) else (null if active else g)
	var day=""
	var read={}
	if parent_game and not parent_game.ui.title:
		read=parent_game.read
		day=parent_game.phase
	else:
		if parent_game:
			var pages_main=parent_game.saves.pages
			chosen=pages_main[parent_game.saves.index].id if not pages_main.is_empty() else ""
		if chosen=="":return
		var book=Book.new()
		book.prefix=stem
		var data=book.read_page(chosen)
		if data.is_empty():return
		read=data.read
		day=chosen
	if read.is_empty():return
	var rows=sketch.Notes.make(read)
	if rows.is_empty() or rows[0].key=="empty":return
	primary=read
	var key={"beanmorning":"dawn","waterlane":"creek","longstreet":"street","halfstorey":"loft","studio":"prints","peachyard":"vine","dorm":"lamp","moonoven":"package","homebus":"bus","midnight":"stay","oldfair":"hill","backhill":"ridge","apricot":"patch","village":"bridge","northyard":"snow","yardmeal":"snow","snowcut":"snow"}.get(day,"")
	if day=="longstreet" and read.has("bean_call"):key="dawn"
	if day in ["apricot","homebus"] and parent_game and not parent_game.ui.title and parent_game.orchard.uphill(parent_game):key="grove"
	main_page=key if rows.any(func(p):return p.key==key) else rows[-1].key

# Only the open copy owns an invitation. The loose sheet is read-only,
# even when opened from the other book at the end of a visit.
# The destination belongs to the visible page in this copy only. Keep the
# chronological route discoverable without making every side visit mandatory.
func offers():
	if not letters or viewing:return []
	var leaf=sketch.current_leaf()
	if leaf=="tube" and Reply.pending(memory,sketch.subject()):return ["halfstorey"]
	if leaf=="package":return ["halfstorey"] if memory.has("batch_for") and not memory.has("loft_exit") else []
	if leaf not in ["bus","prints","vine","lamp"]:return []
	var dates=[]
	var visits=memory.get("lane_visits",[])
	var still_owed=memory.get("photo_for")=="door" and memory.has("peach_out") and not memory.has("photo_pasted")
	var develop=not memory.has("photo_given") and (memory.has("photo_roll") or memory.has("photo_pose"))
	var studio=still_owed or develop or "studio" not in visits
	var porch=not memory.has("peach_out") or (memory.has("photo_given") and not memory.has("peach_photo"))
	var night=not memory.has("jar_downstairs") and not memory.has("jar_seen")
	if leaf=="bus" and not memory.get("lane_round",false):return []
	if leaf=="bus" and studio:dates.append("studio")
	if leaf in ["bus","prints"] and porch:dates.append("peachyard")
	if leaf in ["bus","vine"] and night:dates.append("dorm")
	if not memory.has("batch_for"):dates.append("moonoven")
	elif not memory.has("loft_exit"):dates.append("halfstorey")
	# Put missed visits behind the next date, even after attending a later one.
	if leaf not in ["bus","prints"] and studio:dates.append("studio")
	if leaf=="lamp" and porch:dates.append("peachyard")
	if leaf=="prints" and night:dates.append("dorm")
	return dates

func invitation():
	var stack=offers()
	if stack.is_empty():return ""
	var wish=preferred.get(str(cover)+sketch.current_leaf(),"")
	return wish if wish in stack else stack[0]

func change_invitation(g,by):
	var stack=offers()
	if stack.size()<2:return
	var index=stack.find(invitation())
	preferred[str(cover)+sketch.current_leaf()]=stack[posmod(index+by,stack.size())]
	g.ui.journal.rustle()

func tab_name():
	return "正篇夹页" if viewing else BINDINGS[cover]

func show_primary(g,on):
	if on==viewing:return
	viewing=on
	if on:
		leaf_before=sketch.bookmark()
		letters=true
		sketch.load_notes(primary,main_page,false)
	else:
		main_page=sketch.bookmark()
		sketch.load_notes(memory,leaf_before,tail)
	g.ui.journal.rustle()

func open(g,after=false):
	if opened:return
	tail=after
	opened=true
	letters=after
	bookmarks.clear()
	preferred.clear()
	shelf(g)
	collect_primary(g)
	collect(g)
	swapped=false
	t=.0
	var leaf={"halfstorey":"loft","studio":"prints","peachyard":"vine","dorm":"lamp","moonoven":"package"}.get(g.phase,"bus") if after else ""
	if not after and using_current() and g.phase=="studio":leaf="prints"
	if not after and using_current() and g.phase=="peachyard":leaf="vine"
	if not after and using_current() and g.phase=="dorm":leaf="lamp"
	if not after and using_current() and g.phase in ["apricot","homebus"] and g.orchard.uphill(g):leaf="grove"
	if not after and using_current() and g.north.running and memory.has("pipe_kept") and g.north.land.Blue.inside(g.player.position):leaf="tube"
	var photo=Reply.at_place(memory,recent) if not after and using_current() and g.phase=="halfstorey" else {}
	sketch.load_notes(memory,leaf,after)
	if photo.has("pipe_later"):sketch.show_subject(photo.pipe_kept)
	g.ui.hint_time=.0
	g.ui.journal.rustle()
	g.get_tree().paused=true
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func close(g):
	opened=false
	viewing=false
	primary={}
	letters=false
	memory={}
	resume={}
	sketch.clear()
	g.ui.journal.rustle()
	g.pause_game(false)

func select(g,which):
	which=posmod(which,DAYS.size())
	if which==idx and fold<0 and message<0 and doors.size()==1:return
	idx=which
	pick_doors()
	g.ui.journal.rustle()

func step(dt):
	t+=dt
	if letters:sketch.idle(dt)

func input(g,ev,k,click):
	if swapped or sketch.printing:return
	if sketch.reader.opened:
		sketch.reader.input(g,ev,k,click)
		return
	var p=Vector2(-100,-100)
	if ev is InputEventMouse:p=sketch.fit(g.ui).affine_inverse()*ev.position
	var back=ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_RIGHT
	if not primary.is_empty() and (k==KEY_B or (click and (STUB if letters else EXTRA).has_point(p))):
		show_primary(g,not viewing)
		return
	if k in [KEY_L,KEY_Y,KEY_K,KEY_T,KEY_G]:
		if viewing:show_primary(g,false)
		letters=false
		sketch.playing=false
		select(g,DAYS.find({KEY_L:"halfstorey",KEY_Y:"moonoven",KEY_K:"studio",KEY_T:"peachyard",KEY_G:"dorm"}[k]))
		return
	if k==KEY_C or click and (FLAP if letters else COVER).has_point(p):
		if viewing:show_primary(g,false)
		else:change_cover(g)
		return
	if letters and offers().size()>1 and (k==KEY_R or click and MORE_VISITS.has_point(p)):
		change_invitation(g,-1 if k==KEY_R and ev.shift_pressed else 1)
		return
	if letters and (k in [KEY_ENTER,KEY_KP_ENTER] or click and NEXT_VISIT.has_point(p)):
		var invite=invitation()
		if invite!="":
			select(g,DAYS.find(invite))
			use(g,idx,false,sketch.subject() if sketch.current_leaf()=="tube" else "")
			return
	if k==KEY_F or not letters and click and PAGE.has_point(p):
		if viewing:show_primary(g,false)
		letters=not letters
		sketch.playing=false
		g.ui.journal.rustle()
		return
	if k in [KEY_ESCAPE,KEY_BACKSPACE,KEY_J] or back or click and OUT.has_point(p):
		if letters:
			if viewing:show_primary(g,false)
			letters=false
			sketch.playing=false
			g.ui.journal.rustle()
		elif tail or k==KEY_BACKSPACE and active and g.origin:
			swapped=true
			g.get_tree().paused=false
			if g.origin:g.resume_preview.call_deferred()
			else:g.get_tree().change_scene_to_file("res://scenes/main.tscn")
		else:close(g)
		return
	if letters:
		if sketch.handle_page(g,self,ev,k,click,p):return
		if k in [KEY_E,KEY_ENTER,KEY_SPACE] or click:
			if viewing:show_primary(g,false)
			letters=false
			sketch.playing=false
			g.ui.journal.rustle()
		return
	if (k==KEY_R or click and AGAIN.has_point(p)) and last!="":
		use(g,stand,true)
		return
	if k==KEY_V or click and not messages.is_empty() and CALL.has_point(p):
		next_message(g,-1 if ev.shift_pressed else 1)
		return
	if k==KEY_H or click and CORNER.has_point(p):
		follow_fold(g,-1 if ev.shift_pressed else 1)
		return
	if doors.size()>1 and (k in [KEY_UP,KEY_DOWN] or click and SIDES.has_point(p)):
		choose_door(g,-1 if k==KEY_UP else 1)
		return
	if k in [KEY_W,KEY_A,KEY_LEFT,KEY_UP]:
		select(g,idx-1)
		return
	if k in [KEY_S,KEY_D,KEY_RIGHT,KEY_DOWN,KEY_TAB]:
		select(g,idx+1)
		return
	if k>=KEY_0 and k<=KEY_9:
		select(g,9 if k==KEY_0 else k-KEY_1)
		return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
		select(g,idx+(1 if ev.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1))
		return
	if k in [KEY_E,KEY_ENTER,KEY_SPACE] or click and BUTTON.has_point(p):
		use(g,idx)
		return
	if click:
		for i in DAYS.size():
			if folded(i) and sketch.corner_hit(i,self).has_point(p):
				follow_fold(g,1,i)
				return
			if sketch.hit(i).has_point(p):
				var again=idx==i
				if not again:select(g,i)
				if again or ev.double_click:use(g,idx)
				return

func use(g,which,again=false,from_photo=""):
	if which<0 or swapped:return
	var id=last if again else where()
	var paper=corners[fold] if not again and fold>=0 else {}
	var delivery=message>=0 and not again
	if delivery:paper=messages[message]
	var slip=paper.get("id","")
	if using_current() and not tail:
		# Keep the exact place if we can already walk there. This includes
		# the hill behind the garden in both versions of the afternoon.
		var reachable=slip!="" and g.ui.atlas.invites.reachable(g,paper,g.offered())
		if reachable or (id==last and slip==""):
			close(g)
			if from_photo!="":Reply.point(g,from_photo)
			if reachable:
				expected=paper if delivery else {}
				g.ui.atlas.invites.lead(g,slip)
			return
	swapped=true
	g.locked=true
	if active:
		var now=g.saves.snapshot(g)
		if not tail:g.saves.write_data(g,now)
		if using_current():resume=now
	travel.call_deferred(g,id,slip,paper if delivery else {},from_photo)

func travel(g,id,slip="",delivery={},from_photo=""):
	var tree=g.get_tree()
	var next=g.get_script().new()
	next.preview_save=true
	if active:
		next.origin=g.origin
		g.origin=null
	elif not g.ui.title:next.origin=g
	var back_to_play=next.origin==g
	var was_present=tree.current_scene==g
	g.score.hand_off(g,next.score)
	if back_to_play:
		opened=false
		sketch.clear()
	tree.root.remove_child(g)
	tree.paused=false
	tree.root.add_child(next)
	if was_present:tree.current_scene=next
	next.testing=g.testing
	next.score.copy_preferences(g,next)
	next.score.can_write=g.score.can_write
	next.ui.home.active=true
	next.ui.home.binding=cover
	next.ui.home.expected=delivery
	next.ui.home.chosen=chosen
	next.ui.can_return=next.origin!=null
	next.saves.prefix=stock
	next.saves.pages=pages.duplicate()
	next.ui.sleeve.attach(next.saves)
	var factory=id in ["halfstorey","moonoven","studio","peachyard","dorm"] and id not in memory.get("lane_visits",[])
	var july=id=="village" and "village" not in memory.get("lane_visits",[])
	var data=resume.duplicate(true) if resume else next.saves.snapshot(next)
	if data.id!=id:data.read.erase("husk_again")
	data.id=id
	if july:
		next.saves.restore_data(next,data,false,false)
		next.north.july(next)
		next.pending="village"
		next.play_lines("summer_text")
	elif factory:
		next.saves.restore_data(next,data)
		next.saves.save(next)
		if id=="dorm":next.dorm.september(next,true)
		else:next.play_lines({"halfstorey":"loft_first","moonoven":"batch_first","studio":"photo_first","peachyard":"peach_first"}[id])
	else:
		next.saves.restore_data(next,data)
		next.saves.save(next)
		var hint=BINDINGS[cover]+"    ·    "+("J   回北巷" if not next.origin else "J   换地方    ·    退格回正篇")
		if shadow!="":hint=shadow+"    ·    "+hint
		if slip!="":next.ui.atlas.invites.lead(next,slip,shadow!="")
		else:next.ui.tip(hint,5.5)
	if from_photo!="":Reply.point(next,from_photo)
	if back_to_play:
		primary={}
		memory={}
		resume={}
	else:g.queue_free()

func draw(u):
	sketch.draw(u,self)
