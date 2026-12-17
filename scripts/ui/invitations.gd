extends RefCounted
# An insert in the map. These invitations point back into play. They
# never run a minigame on an empty stage or set story flags by hand.
const Corners=preload("res://scripts/chapters/paper_corners.gd")
const Trail=preload("res://scripts/chapters/paper_trail.gd")
const Pen=preload("res://scripts/ui/paper_figures.gd")
const Places=preload("res://scripts/ui/threads.gd")
const Things=preload("res://scripts/play/things.gd")
const OPEN=Rect2(183,25,148,65)
const PREV=Rect2(39,123,74,80)
const NEXT=Rect2(376,123,74,80)
const OTHER=Rect2(407,27,245,76)
const BACK=Rect2(12,679,264,76)
const GO=Rect2(1162,612,267,78)
const AGAIN=Rect2(928,612,225,78)
const HERE=Rect2(684,612,240,78)
const GOLD=Color("efc18b")
const CHALK=Color("e0d6c3")
const GRAY=Color("bdb4a5")
const DAWN=Color("dab18d")
const INK=Color("403938")
const BLUE=Color("494142")
const RED=Color("9c5146")
const PAGE=[Color("dad9c6"),Color("ddd6bf"),Color("d3d8cb"),Color("e2d6ba"),Color("d5d9c5"),Color("dad4c9"),Color("d7d7c5"),Color("ded6c5"),Color("d5dbc5"),Color("e1d9c6")]
var active=false
var group=0
var leaf=0
var folder=[Vector2i(0,0),Vector2i(Trail.SCHOOL.size(),0)]
var source=""
var available={}
var changed_at=.0
var sketch=Pen.new()

func row(i):
	return Rect2(60.,208.+i*61.,612.,60.)

func sheet_of(i):
	return floori(Trail.position(i)/float(Trail.PER_PAGE))

func page_count():
	var bundle=Trail.FAMILY if Trail.family(group) else Trail.SCHOOL
	return ceili(bundle.size()/float(Trail.PER_PAGE))

func piles():
	var start=(Trail.SCHOOL.size() if Trail.family(group) else 0)+sheet_of(group)*Trail.PER_PAGE
	var end=Trail.PILES.size() if Trail.family(group) else Trail.SCHOOL.size()
	return range(start,mini(end,start+Trail.PER_PAGE))

func next_sheet(g,a,by):
	var first=Trail.SCHOOL.size() if Trail.family(group) else 0
	select(g,a,first+posmod(sheet_of(group)+by,page_count())*Trail.PER_PAGE,0)

func turn(g,a):
	var shelf=int(Trail.family(group))
	folder[shelf]=Vector2i(group,leaf)
	var old=folder[1-shelf]
	select(g,a,old.x,old.y)

func note():
	return Trail.PILES[group].notes[leaf]

func select(g,a,i,j):
	i=posmod(i,Trail.PILES.size())
	j=posmod(j,Trail.PILES[i].notes.size())
	if i==group and leaf==j:return
	if Trail.family(i)!=Trail.family(group):folder[int(Trail.family(group))]=Vector2i(group,leaf)
	group=i
	leaf=j
	changed_at=a.time
	g.ui.journal.rustle()

func reset():
	active=false
	available.clear()

# Return a real world binding, not just a matching chapter number.
# Some river objects only enter the viewfinder list close to the water.
func visible_spot(g,p):
	if p.entry=="studio":return g.studio.before(g,p.spot)
	if p.get("via","") in ["wrong_address","grove_latch","patch_crate"]:
		return p.spot if g.read.has(p.via) else p.via
	if p.has("via") and not g.late_summer.land.active:return p.via
	return p.spot

func reachable(g,p,offered):
	if g.west.active or g.ui.title or g.ui.final or g.focusing or g.phase in Things.FEVER:return false
	if p.spot=="":
		return p.id=="again" and g.phase in ["lastdesk","lastglass"]
	if not g.spots.has(p.spot):return false
	if p.get("via","")=="patch_crate":return g.north.running and g.north.land.unlocked and not g.late_summer.land.active and not g.read.has(p.spot)
	if p.get("via","")=="grove_latch":return g.north.running and g.north.land.unlocked and not g.late_summer.land.active and (p.spot!="grove_cup" or not g.read.has(p.spot))
	if g.late_summer.land.active or p.has("via"):return visible_spot(g,p) in offered
	if p.spot=="walkform":return "route" in g.ui.pocket.actions.values()
	if p.spot=="shoal":return g.north.running
	if p.spot=="tile_elbow":return g.north.running and g.north.land.unlocked
	if p.spot.begins_with("tile_"):return g.north.running and g.north.land.unlocked and (p.spot=="tile_fan" or not g.read.has(p.spot))
	if p.spot.begins_with("patch_"):return g.north.running and g.north.land.unlocked and not g.read.has(p.spot)
	if p.spot=="husk_seeds":return g.phase=="homebus" and not g.read.has(p.spot)
	if p.spot in ["sunshower","shells"]:return g.north.running and g.north.land.unlocked
	return p.spot in offered

func open(g,a,wanted=""):
	active=true
	changed_at=a.time
	available.clear()
	var focus_id=a.selected_id(g.ui,true)
	if a.can_look and not a.wet:
		g.ui.pocket.ensure(g)
		var offered=g.offered()
		for pile in Trail.PILES:
			for p in pile.notes:
				if reachable(g,p,offered):available[p.id]=true
	if not a.thread and not a.campus and not a.county.active and not a.near.active and a.anchor_id!="" and Places.root_of(a.anchor_id)==g.ui.leaf and a.branch==a.nearest_stop(g.ui,a.anchor_id):
		focus_id=a.anchor_id
	if focus_id=="" or focus_id=="west":focus_id=a.anchor_id
	var scope=focus_id+" / "+a.here
	# Reopening the same sheet doesn't lose a selection. On a new walk,
	# prefer what is within reach unless a different map stop was chosen.
	if source!=scope:
		var best=0
		for i in Trail.PILES.size():
			var items=Trail.PILES[i].notes
			for j in items.size():
				var p=items[j]
				var rank=1 if focus_id!="" and Places.root_of(p.entry)==Places.root_of(focus_id) else 0
				if p.entry==focus_id:rank=7
				if p.id in available:
					rank=maxi(rank,6 if a.here!=focus_id else 8)
					if a.here==focus_id and Corners.left(a.now,p.id):rank+=4
				if rank>0 and not a.now.has(p.when):rank+=1
				if rank>best:
					best=rank
					group=i
					leaf=j
		source=scope
	if wanted!="":
		for i in Trail.PILES.size():
			var batch=Trail.PILES[i].notes
			for j in batch.size():
				if batch[j].id==wanted:
					group=i
					leaf=j
	g.ui.journal.rustle()

func lead(g,id,from_backup=false):
	var p=Trail.find(id)
	if p.is_empty():return
	var pocket=g.ui.pocket
	pocket.ensure(g)
	var same=reachable(g,p,g.offered())
	if same and p.spot!="":
		var use="route" if p.spot=="walkform" else ""
		var spot=visible_spot(g,p)
		var at=pocket.at(g,spot) if use!="" else g.spots[spot][0]
		pocket.flag(g,at,p.title,spot,use)
		if p.entry=="studio" and spot!=p.spot:pocket.pin["beyond"]=p.spot
		if spot in ["wrong_address","grove_latch","shade_deck","patch_crate"] and spot!=p.spot:pocket.pin["beyond"]=p.spot
	g.idle=.0
	var hint=g.spots[visible_spot(g,p)][1] if same and g.late_summer.land.active else p.find
	if not same and g.read.has(p.when):hint=p.echo
	if from_backup:hint="借用备份   ·   "+hint
	g.ui.tip(hint,6.7)

func go(g,a):
	var p=note()
	a.close(g)
	if g.ui.title:
		g.saves.preview(g,p.entry)
		lead(g,p.id)
	else:g.revisit_chapter(Places.root_of(p.entry),p.entry,{},false,p.id)

func input(g,a,ev,k,click):
	var mouse=ev is InputEventMouse
	var pos=a.takeoff(g.ui).affine_inverse()*ev.position if mouse else Vector2(-500,-500)
	var b=ev.button_index if ev is InputEventMouseButton and ev.pressed else 0
	if k==KEY_M:
		a.close(g)
		return
	if k in [KEY_ESCAPE,KEY_V,KEY_BACKSPACE] or b==MOUSE_BUTTON_RIGHT or click and BACK.has_point(pos):
		reset()
		a.last_mouse=g.ui.get_local_mouse_position()
		g.ui.journal.rustle()
		return
	if k in [KEY_E,KEY_ENTER,KEY_SPACE] or click and GO.has_point(pos):
		go(g,a)
		return
	if k==KEY_R or click and AGAIN.has_point(pos):
		a.again(g)
		return
	if k==KEY_H or click and HERE.has_point(pos):
		var id=note().id
		if id in available:
			a.close(g)
			lead(g,id)
		return
	if page_count()>1 and k in [KEY_PAGEUP,KEY_PAGEDOWN]:
		next_sheet(g,a,-1 if k==KEY_PAGEUP else 1)
		return
	if k in [KEY_TAB,KEY_PAGEUP,KEY_PAGEDOWN] or click and OTHER.has_point(pos):
		turn(g,a)
		return
	if k>=KEY_0 and k<=KEY_9 and posmod(k-KEY_1,10)<piles().size():
		select(g,a,piles()[posmod(k-KEY_1,10)],0)
		return
	if k in [KEY_RIGHT,KEY_D,KEY_LEFT,KEY_A] or click and (PREV.has_point(pos) or NEXT.has_point(pos)):
		select(g,a,group+(-1 if k in [KEY_LEFT,KEY_A] or PREV.has_point(pos) else 1),0)
		return
	if k in [KEY_DOWN,KEY_S,KEY_UP,KEY_W] or b in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		var inc=-1 if k in [KEY_UP,KEY_W] or b==MOUSE_BUTTON_WHEEL_UP else 1
		if mouse and pos.y<205.:select(g,a,group+inc,0)
		else:select(g,a,group,leaf+inc)
		return
	if click:
		for j in Trail.PILES[group].notes.size():
			if row(j).has_point(pos):
				select(g,a,group,j)
				if ev.double_click:go(g,a)
				return

func label(u,a,pos):
	var color=GOLD if OPEN.has_point(pos) else Color("dbbda0")
	var p=OPEN.position+Vector2(4,24)
	u.draw_colored_polygon(PackedVector2Array([p,p+Vector2(16,-3),p+Vector2(23,3),p+Vector2(22,22),p+Vector2(1,24)]),color)
	u.draw_polyline(PackedVector2Array([p+Vector2(14,-3),p+Vector2(16,5),p+Vector2(24,4)]),Color("63463c"),1.55,true)
	u.draw_line(p+Vector2(5,10),p+Vector2(16,9),Color("81574b"),1.7,true)
	u.draw_line(p+Vector2(6,15),p+Vector2(14,14),Color("81574b"),1.6,true)
	a.mark(u,"纸条",Vector2(219,70),24,color)
	if OPEN.has_point(pos):a.mark(u,"V",Vector2(278,70),21,color,0,26,u.press.narrow)

func fold(u,p,which,has,base,age,turn):
	var d=u.press
	var time=clampf(age*4.7,0.,1.)
	var slide=pow(1.-time,3.)
	var tr=base*Transform2D([-.053,-.018,-.032,.019,-.045,-.014,-.03,-.025,-.041,-.017][group%PAGE.size()]-.022*slide,Vector2(754 if group!=3 else 772,55 if group!=3 else 26)+Vector2(14,-8)*slide)
	u.draw_set_transform_matrix(tr)
	var paper=PAGE[group%PAGE.size()]
	var shape=PackedVector2Array([Vector2(6,0),Vector2(578,0),Vector2(618,38),Vector2(615,546),Vector2(609,553),Vector2(6,556)])
	for i in range(52,-1,-1):
		shape.append(Vector2(5.+3.*sin(i*18.045)+2.*sin(i*5.18),i*10.4+3.1))
	u.draw_set_transform_matrix(tr*Transform2D(-.017,Vector2(8,15)))
	u.draw_colored_polygon(shape,Color("19140f8b"))
	u.draw_set_transform_matrix(tr*Transform2D(.019,Vector2(5,1)))
	u.draw_colored_polygon(shape,paper.darkened(.235))
	u.draw_set_transform_matrix(tr)
	u.draw_colored_polygon(shape,paper)
	var c=Color("46667428")
	for i in 13:u.draw_line(Vector2(27,57+i*39),Vector2(602,55+i*39),c,1.45,true)
	u.draw_line(Vector2(40,5),Vector2(42,550),Color("9d554958"),1.4,true)
	u.draw_line(Vector2(46,5),Vector2(47,549),Color("9d554932"),1.,true)
	for i in 9:
		var q=Vector2(21+1.4*sin(float(i)*4.8),35+i*59)
		u.draw_circle(q+Vector2(0,2),4.2,paper.lightened(.23))
		u.draw_circle(q,4.4,Color("495555"))
	# Faint fold shadows. Keep the pencilled message easy to read.
	u.draw_line(Vector2(322,1),Vector2(317,553),Color("58534512"),5.,true)
	u.draw_line(Vector2(320,1),Vector2(315,553),Color("fff3d936"),1.7,true)
	u.draw_line(Vector2(9,338),Vector2(610,330),Color("4b484126"),1.3,true)
	u.draw_line(Vector2(8,340),Vector2(610,332),Color("fff3d946"),2.,true)
	u.draw_colored_polygon(PackedVector2Array([Vector2(577,0),Vector2(569,48),Vector2(618,38)]),paper.darkened(.133))
	u.draw_colored_polygon(PackedVector2Array([Vector2(578,0),Vector2(575,41),Vector2(618,38)]),paper.lightened(.32))
	var family=Trail.family(group)
	var hello={"妹妹":"哥，","爷爷":"小然，","父亲":"小然，","奶奶":"小然，","婶子":"来，"}.get(p.by,"远然，" if p.by!="远然" else "记在手上，")
	d.print_ink(u,hello,Vector2(75,50),28,INK,d.hand)
	d.print_ink(u,("县 中     ·     " if p.entry=="dorm" else "县 城     ·     " if p.entry in ["studio","peachyard"] else "河 湾     ·     " if family and p.entry!="longstreet" else ("镇 上     ·     " if family else "三 班     ·     "))+p.where,Vector2(545,48),20,Color("675651"),d.narrow,2,0,330)
	for i in 2:
		d.print_ink(u,p.voice[i],Vector2(98-19*i,98+42*i),29,INK,d.hand,0,0,488)
	sketch.draw(u,p.id,tr,turn)
	u.draw_set_transform_matrix(tr*Transform2D(-.088,Vector2(531,297)))
	d.print_ink(u,p.by,Vector2.ZERO,31,BLUE,d.hand,1)
	u.draw_polyline(PackedVector2Array([Vector2(-40,9),Vector2(-5,7),Vector2(48,9),Vector2(9,13)]),Color(BLUE,.56),1.36,true)
	u.draw_set_transform_matrix(tr)
	d.print_ink(u,p.find,Vector2(66,384),26,RED,d.hand,0,0,526)
	for j in 2:d.print_ink(u,p.hands[j],Vector2(66,444+j*39),24,BLUE,d.hand,0,0,527)
	if has:
		u.draw_set_transform_matrix(tr*Transform2D(-.032,Vector2(582,519)))
		d.print_ink(u,p.echo,Vector2.ZERO,23,RED,d.hand,2,0,488)
		u.draw_set_transform_matrix(tr)
	else:
		d.print_ink(u,str((Trail.position(group)+1)%Trail.PER_PAGE)+"   /   "+str(which+1),Vector2(580,532),20,Color(BLUE,.66),d.mono,2)

func draw(u,a,mouse):
	var d=u.press
	var pile=Trail.PILES[group]
	var p=note()
	var age=maxf(0.,a.time-changed_at)
	var family=Trail.family(group)
	a.mark(u,"回家路上" if family else "课间纸条",Vector2(56,90),50)
	var tint=GOLD if OTHER.has_point(mouse) else GRAY
	a.mark(u,"Tab    "+("课间纸条" if family else "回家路上"),Vector2(621,85),25,tint,2,208,d.hand)
	var center=Vector2(245,175)
	var size_here=Trail.FAMILY.size() if family else Trail.SCHOOL.size()
	for step in [-1,1]:
		var area=PREV if step<0 else NEXT
		var xy=area.get_center()
		var c=GOLD if area.has_point(mouse) else CHALK
		u.draw_polyline(PackedVector2Array([xy+Vector2(-9*step,-11),xy+Vector2(3*step,0),xy+Vector2(-10*step,13)]),c,2.43,true)
	a.mark(u,pile.name,center,36,GOLD,1,261,d.hand)
	a.mark(u,"%d  /  %d"%[Trail.position(group)+1,size_here],Vector2(618,171),21,GRAY,2,116,d.narrow)
	var stroke=PackedVector2Array([Vector2(123,189),Vector2(240,187),Vector2(365,184),Vector2(318,191)])
	u.draw_polyline(stroke,Color(GOLD,.47),1.25,true)
	for j in pile.notes.size():
		var hit=row(j)
		var n=pile.notes[j]
		var on=j==leaf
		var at=hit.position+Vector2(51,41)
		var hue=GOLD if on else (DAWN if hit.has_point(mouse) else CHALK)
		if on:d.corner(u,at-Vector2(32,10),GOLD)
		if n.entry in a.saved:a.bookmark(u,at+Vector2(537,-10),n.entry)
		a.mark(u,n.title,at,33 if on else 28,hue,0,319)
		var tag=n.where
		if n.id in available:tag=("有折角   " if Corners.left(a.now,n.id) else "附近   ")+tag
		a.mark(u,tag,at+Vector2(511,-1),23,DAWN if n.id in available else GRAY,2,192,d.hand)
	fold(u,p,leaf,a.now.has(p.when),a.takeoff(u),age,a.time)
	u.draw_set_transform_matrix(a.takeoff(u))
	var live=p.id in available
	if live:a.mark(u,"H   接着找" if Corners.left(a.now,p.id) else ("H   记住方向" if p.spot!="" else "H   回到这里"),Vector2(804,665),26,GOLD if HERE.has_point(mouse) else CHALK,1)
	if p.entry in a.saved:a.mark(u,"R   我的书签",Vector2(1040,665),26,GOLD if AGAIN.has_point(mouse) else DAWN,1)
	a.mark(u,"E   选读这天",Vector2(1294,665),30,CHALK if GO.has_point(mouse) else GOLD,1)
	if GO.has_point(mouse):d.corner(u,Vector2(1179,653),GOLD)
	a.mark(u,"Esc    放回地图",Vector2(45,733),23,GOLD if BACK.has_point(mouse) else CHALK,0,241,d.hand)
	a.mark(u,"← →  换一摞     ↑ ↓  挑一张",Vector2(335,733),22,GRAY,0,370,d.narrow)
	var hint="选读不改存档" if a.mode==1 or a.mode==2 and not u.can_return else "选读不改存档    ·    退格回原处"
	if a.torn==p.entry and a.time<a.until:hint="这张书签受潮了。按 E 还可以单独读。"
	a.mark(u,hint,Vector2(1395,733),22,GRAY,2,693,d.narrow)
