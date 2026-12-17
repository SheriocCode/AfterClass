extends RefCounted
# A single landscape. The paths, graphite outlines, steam and pencil labels
# stay legible under the same transform used for the hit areas.
const SIZE=Vector2(1440,810)
const Notes=preload("res://scripts/chapters/riverside_notes.gd")
const Pipe=preload("res://scripts/play/cold_pipe.gd")
const Film=preload("res://scripts/play/three_seconds.gd")
const AlbumPrint=preload("res://scripts/ui/album_print.gd")
const LETTERS=Rect2(420.,11.,278.,65.)
const PREV=Rect2(493,719,169,79)
const NEXT=Rect2(670,719,209,79)
const KEEP=Rect2(893,719,256,79)
const PLAY=Rect2(744,444,562,146)
const CUT=Rect2(1111,590,194,77)
const LOC=[Vector2(157,404),Vector2(354,245),Vector2(383,538),Vector2(747,617),Vector2(586,406),Vector2(759,202),Vector2(176,569),Vector2(1167,435),Vector2(986,272),Vector2(1139,587),Vector2(1233,224),Vector2(918,449),Vector2(936,603),Vector2(552,176),Vector2(564,592)]
const PAPER=Color("d7dfcf")
const CHALK=Color("f3eccf")
const BLUE=Color("8baca9")
const SPRUCE=Color("395961")
const MIST=Color("729598")
const LIGHT=Color("ffce87")
const MADDER=Color("c57651")
const DEEP=Color("142a31")
const INK=Color("30434a")
var u
var d
var t=.0
var tucked=-1
var photo
var reader=preload("res://scripts/play/borrow.gd").new()
var tune
var source={}
var pits=preload("res://scripts/ui/pit_album.gd").new()
var remembered
var pictures={}
var print_card
var lantern=preload("res://scripts/ui/lantern_page.gd").new()
var package_back=false
var contact=preload("res://scripts/ui/proof_book.gd").new()
var ember_time=4.
var summer
var basis
var pen=preload("res://scripts/ui/paper_figures.gd").new()

func fit(ui):
	var s=minf(ui.size.x/SIZE.x,ui.size.y/SIZE.y)
	return Transform2D(.0,Vector2.ONE*s,.0,(ui.size-SIZE*s)*.5)

func hit(i):
	return Rect2(LOC[i]-Vector2(88,58),Vector2(176,84))

var leaves=[]
var page=0
var clip_names=[]
var frames=[]
var film_slot=0
var position=.0
var playing=false
var printing=false
var cue=""
var age=.0
var last_print=""
var flick=.0
var north_date=""

func subject():
	if current_leaf()!="tube":return ""
	return leaves[page].photo

func set_picture():
	remembered=null
	if current_leaf()!="tube":return
	# Never keep a reference to a different cover, even when page numbers match.
	if pictures.is_empty():
		for shot in Pipe.Reply.shots(source):
			pictures[shot.pipe_kept]=Pipe.glimpse(shot)
	remembered=pictures.get(subject())

func show_subject(name):
	var at=leaves.find_custom(func(leaf):return leaf.get("photo","")==name)
	if at<0:return
	page=at
	set_picture()

func strip_hit(i):
	return Rect2(1199.+i*1.27,166.+46.*i,77.,46.)

func switch_shot(g,i):
	var current=subject()
	var names=pictures.keys()
	if names.is_empty() or current=="":return
	var to=names[posmod(i,names.size())]
	if current==to:return
	if is_instance_valid(tune):tune.queue_free()
	show_subject(to)
	flick=.41
	g.ui.journal.rustle()

func current_leaf():
	return leaves[page].key if not leaves.is_empty() else ""

# Used only while the map is open. There can be two spreads with the
# same title, and two letters you can read without turning a page.
func bookmark():
	return {"page":page,"tucked":tucked,"view":contact.selected,"reverse":contact.back,"lamp":lantern.pick,"letter":leaves[page].get("post","") if current_leaf()=="post" else ""}

func load_notes(data,match_key="",after=false):
	clear()
	source=data
	leaves=Notes.make(data)
	pits.setup(data)
	lantern.open(data,match_key.get("lamp",-1) if match_key is Dictionary else -1)
	page=leaves.size()-1 if after else 0
	if match_key is Dictionary:
		page=clampi(match_key.page,0,leaves.size()-1)
		tucked=match_key.tucked
		if current_leaf()=="post" and match_key.letter in data.get("lane_notes",[]):
			leaves[page]=preload("res://scripts/chapters/word_from_home.gd").leaf(match_key.letter)
	elif match_key!="":
		for i in leaves.size():
			if leaves[i].key==match_key:
				page=i
				break
	if data.has("photo_roll"):
		contact.load_roll(data)
		if match_key is Dictionary and match_key.get("view",-1)>=0 and match_key.view<contact.roll.size():
			contact.selected=match_key.view
			contact.back=match_key.get("reverse",false)
	set_picture()
	if data.has("husk_to"):print_card=preload("res://scripts/world/after_sun.gd").rubbing(data.husk_trace)
	for key in Film.SUBJECTS:
		var strip=data.get("north_reel",{}).get(key,[])
		if strip.size()>0:clip_names.append(key)
	if data.has("husk_shot"):clip_names.append("imagined")
	summer=preload("res://scripts/chapters/atlas_data.gd").summer(data)
	north_date="七月廿九" if data.get("north_shift",false) else "七月廿六"
	if not clip_names.is_empty():
		var first=maxi(0,clip_names.find(data.get("north_cut","")))
		expose(data,clip_names.find("imagined") if current_leaf()=="cool" and data.has("husk_shot") else first)

func clear():
	tucked=-1
	package_back=false
	ember_time=4.
	source={}
	pits.clear()
	if is_instance_valid(tune):tune.queue_free()
	reader.opened=false
	remembered=null
	pictures.clear()
	contact.clear()
	print_card=null
	photo=null
	leaves.clear()
	clip_names.clear()
	frames.clear()
	playing=false
	flick=.0
	position=.0
	film_slot=0
	age=.0
	page=0
	cue=""

func expose(data,i):
	if clip_names.is_empty():return
	film_slot=posmod(i,clip_names.size())
	frames.clear()
	var name=clip_names[film_slot]
	var strip=data.husk_shot if name=="imagined" else data.north_reel[name]
	for frame in strip:
		var tex=Film.develop(frame)
		if tex:frames.append(tex)
	position=.0
	photo=null if frames.is_empty() else frames[floori(frames.size()*.5)]
	playing=false

func idle(dt):
	if reader.opened:
		reader.tick(dt)
		return
	if printing:return
	if current_leaf()=="grove":pits.tick(dt)
	if current_leaf()=="lamp":lantern.time+=dt
	if current_leaf()=="ember":ember_time=minf(4.,ember_time+dt)
	age=maxf(.0,age-dt)
	flick=move_toward(flick,.0,dt*5.59)
	if not playing or frames.is_empty():return
	position=fposmod(position+dt,3.)
	photo=frames[floori(frames.size()*position/3.)]

func turn(g,by):
	if leaves.size()<=1:return
	if is_instance_valid(tune):tune.queue_free()
	pits.restore()
	package_back=false
	ember_time=4.
	page=posmod(page+by,leaves.size())
	set_picture()
	if current_leaf()=="cool" and "imagined" in clip_names:expose(source,clip_names.find("imagined"))
	playing=false
	flick=signf(by)
	g.ui.journal.rustle()

func keep_page(g,a):
	if printing or DisplayServer.get_name()=="headless":return
	printing=true
	var out=g.get_viewport()
	g.ui.queue_redraw()
	await RenderingServer.frame_post_draw
	var image=out.get_texture().get_image()
	if image and not image.is_empty():
		var ratio=minf(image.get_width()/SIZE.x,image.get_height()/SIZE.y)
		var rect=Rect2i(Vector2i((Vector2(image.get_size())-SIZE*ratio)*.5),Vector2i(SIZE*ratio))
		image=image.get_region(rect)
	var base="回北巷_"+a.tab_name()+"_"+leaves[page].title.replace(" ","")
	if current_leaf()=="prints" and contact.selected>=0:base+="_%02d_"%(contact.selected+1)+("背" if contact.back else "正")
	if current_leaf()=="tube":base+="_"+leaves[page].sub
	if current_leaf()=="post":base+="_"+leaves[page].aside
	last_print=AlbumPrint.print_page(image,base,g.testing or "--photos" in OS.get_cmdline_user_args())
	cue="收进相册了" if last_print!="" else "没能保存，再试一次"
	age=3.57
	printing=false
	g.snd.fx("note" if last_print!="" else "tick",-15.,.919,null,true)

func taps(_a):
	return current_leaf()=="snow" and not source.get("lane_beats",[]).is_empty()

func unfold(g,a,by):
	var list=source.lane_notes
	var pos=list.find(leaves[page].post)
	leaves[page]=a.Route.Words.leaf(list[posmod(pos+by,list.size())])
	flick=signf(by)
	g.ui.journal.rustle()

func handle_page(g,a,ev,k,click,p):
	if printing:return true
	var scroll=ev is InputEventMouseButton and ev.pressed
	if (k==KEY_END or click and LETTERS.has_point(p)) and not source.get("lane_notes",[]).is_empty() and leaves.size()>1:
		if current_leaf()=="post":
			turn(g,maxi(0,tucked)-page)
		else:
			tucked=page
			turn(g,leaves.find_custom(func(s):return s.key=="post")-page)
		return true
	if current_leaf()=="tube":
		if k==KEY_TAB and pictures.size()>1:
			switch_shot(g,pictures.keys().find(subject())+(-1 if ev.shift_pressed else 1))
			return true
		if click and pictures.size()>1:
			for i in pictures.size():
				if strip_hit(i).has_point(p):
					switch_shot(g,i)
					return true
		if k in [KEY_X,KEY_Z] or click and PLAY.has_point(p):
			if is_instance_valid(tune):tune.queue_free()
			tune=Pipe.Knock.repeat(g.snd,Pipe.Reply.find_shot(source,subject()).pipe_taps,k==KEY_X or click and p.x>1025.,true)
			return true
		if k==KEY_TAB or click and CUT.has_point(p):return true
	if current_leaf()=="post":
		if k in [KEY_X,KEY_Z] or click and PLAY.has_point(p):
			if source.lane_notes.size()>1:unfold(g,a,-1 if k==KEY_X or click and p.x<1025. else 1)
			return true
		if k==KEY_TAB or click and CUT.has_point(p):return true
	if current_leaf()=="ember":
		if k==KEY_Z or click and (PLAY.has_point(p) or CUT.has_point(p)):
			ember_time=.0
			g.snd.fx("pencil",-19.,.931,null,true)
			return true
		if k==KEY_TAB:return true
	if current_leaf()=="lamp":
		if k in [KEY_Z,KEY_TAB,KEY_X] or click and (PLAY.has_point(p) or CUT.has_point(p)):
			lantern.change(g,-1 if k==KEY_X else 1)
			return true
	if current_leaf()=="prints" and contact.handle(g,ev,k,click,p,self):return true
	if current_leaf()=="package":
		if k==KEY_Z or click and (PLAY.has_point(p) or CUT.has_point(p)):
			if source.has("batch_gold") and source.has("batch_for"):
				package_back=not package_back
				g.ui.journal.rustle()
			return true
		if k==KEY_TAB:return true
	if current_leaf()=="grove" and source.has("grove_moves"):
		if k==KEY_Z or click and PLAY.has_point(p):
			pits.toggle(g)
			return true
		if k==KEY_TAB or click and CUT.has_point(p):return true
	if current_leaf()=="dawn":
		var soft=k==KEY_Z or (click and PLAY.has_point(p) and p.x<1025.)
		var far=k==KEY_X or (click and PLAY.has_point(p) and p.x>=1025.)
		if soft or far:
			if is_instance_valid(tune):tune.queue_free()
			tune=preload("res://scripts/audio/leaf_call.gd").listen(g.snd,source.get("bean_song",[]),far,true)
			return true
		if k==KEY_TAB or click and CUT.has_point(p):return true
	if current_leaf()=="loft":
		if k==KEY_V or click and PLAY.has_point(p):
			if source.has("loft_page"):
				reader.setup(g,source,true)
			return true
		if k==KEY_Z or click and CUT.has_point(p):
			if is_instance_valid(tune):tune.queue_free()
			tune=preload("res://scripts/audio/banister.gd").repeat(g.snd,source.get("loft_rhythm",[]),true)
			return true
	if k==KEY_P or click and KEEP.has_point(p):
		keep_page(g,a)
		return true
	if k in [KEY_LEFT,KEY_UP,KEY_A,KEY_W,KEY_PAGEUP] or scroll and ev.button_index==MOUSE_BUTTON_WHEEL_UP or click and PREV.has_point(p):
		turn(g,-1)
		return true
	if k in [KEY_RIGHT,KEY_DOWN,KEY_S,KEY_D,KEY_PAGEDOWN] or scroll and ev.button_index==MOUSE_BUTTON_WHEEL_DOWN or click and NEXT.has_point(p):
		turn(g,1)
		return true
	if (k==KEY_TAB or click and CUT.has_point(p)) and not taps(a):
		if clip_names.size()>1:
			expose(source,film_slot+1)
			g.ui.journal.rustle()
		return true
	if k==KEY_Z or click and (PLAY.has_point(p) or taps(a) and CUT.has_point(p)):
		if taps(a):
			preload("res://scripts/audio/chopsticks.gd").repeat(g.snd,source.lane_beats,true)
		elif photo:
			playing=not playing
			g.snd.fx("key",-18.,1.04,null,true)
		return true
	return false

func line(x,y,a,b,c=PAPER,w=1.5):
	u.draw_line(Vector2(x,y),Vector2(a,b),c,w,true)

func knot(x,y,r,c):
	u.draw_circle(Vector2(x,y),r,c,true,-1.,true)

func ring(x,y,r,c,w=1.5):
	u.draw_arc(Vector2(x,y),r,-.3,TAU-.45,27,c,w,true)

func strokes(xy,c,w=1.6,off=Vector2.ZERO):
	var p=PackedVector2Array()
	for j in range(0,xy.size(),2):p.append(off+Vector2(xy[j],xy[j+1]))
	u.draw_polyline(p,c,w,true)

func flat(xy,c,off=Vector2.ZERO):
	var p=PackedVector2Array()
	for j in range(0,xy.size(),2):p.append(off+Vector2(xy[j],xy[j+1]))
	u.draw_colored_polygon(p,c)

func halo(x,y,r,ink,w):
	for j in 12:knot(x,y,r*(1.-j*.079),Color(ink,.117*w))

func ink(words,x,y,n,c=PAPER,anchor=0,maxw=0,face=null):
	d.print_ink(u,words,Vector2(x,y),n,c,d.hand if not face else face,anchor,1,maxw)

func half(x,y,k):
	return .671*sin(x*.017+k*7.713)+.211*sin((x+y)*.052)+cos(x*.089-y)*.113+sin(x*3.143+k)*.072

func hills():
	var j=0
	for info in [[188.,57.,"6a858513"],[235.,63.,"76969b13"],[315.,67.,"8296980b"]]:
		var q=PackedVector2Array()
		for i in 248:
			var x=i*6.-15.
			var y=info[0]+cos(x*.0083+j)*info[1]*.49+half(x,34.*j,j)*info[1]-26.*exp(-absf(x-1013.)*.009)
			q.append(Vector2(x,y))
		u.draw_polyline(q,Color("a9b3ae32"),1.24,true)
		q.append(Vector2(1467,819))
		q.append(Vector2(-16,819))
		u.draw_colored_polygon(q,Color(info[2]))
		j+=1
	halo(869,133,119,MADDER,.041)
	knot(869,132,31,Color("e39e728b"))
	for i in 8:line(815.-9*sin(i),129.+i*4,907.+7*cos(i),127.+i*4,Color(DEEP,.39),2.12)
	for i in 81:
		var x=fposmod(i*137.781,1438.)
		var y=168.+half(x,4*i,0)*47.
		line(x,y,x+43.+43*sin(i*.319),y-1.,Color("dbdbc51a"),1.)
	for i in 6:
		var x=562.+34*i+12*sin(i*4.)+t*1.23
		var y=96.+29*sin(i*.761)+5*sin(i*13.+t)
		var flap=sin(t*3.311+i*1.63)*4.
		strokes([-8,flap-3,-4,-2,0,2,4,-3,7,flap-4],Color(BLUE,.59),1.43,Vector2(fposmod(x,1550.)-46,y))
	for i in 61:
		var x=35.+fposmod(65.316*i+sin(t+i)*11.,435.)
		var y=fposmod(i*191.34+t*(7.+3.*sin(i)),390.)
		knot(x,y+132.,.43+.81*absf(sin(33*i)),Color(CHALK,.144+.153*absf(sin(t*.5+i))))

func water():
	for j in 23:
		var pts=PackedVector2Array()
		for i in 174:
			var x=-12.+i*8.55
			var y=520.+j*2.9+sin(x*.009-.8)*21.-43.*cos(x*.011+.61)+9.*sin(x*.018)+half(x,32*j,1)*3.
			pts.append(Vector2(x,y))
		var k=j==0 or j==22
		u.draw_polyline(pts,Color(MIST,.39 if k else .084),1.43 if k else 2.185,true)
	for i in 116:
		var x=fposmod(i*85.793+t*1.922,1470.)-24.
		var y=525.+fposmod(i*317.,52.)+sin(x*.009-.8)*21.-43.*cos(x*.011+.61)+9.*sin(x*.018)
		line(x,y,x+14.+13*sin(i),y-1.,Color(BLUE,.233+.133*cos(t+i)),1.171)
	# An old footbridge, cedar boards laid over iron angles.
	flat([678,495,716,488,764,580,717,590],Color("263b3d"))
	for i in 17:
		var a=i/16.
		line(678+a*39,495+a*95,716+a*48,488+a*92,Color(PAPER,.59),2.02)
	for j in [0,1]:
		for i in range(6):
			var x=678+38*j+(7.8+1.8*j)*i
			var y=495-7*j+(19.-.6*j)*i
			line(x,y-23,x,y+7,BLUE,2.367)
			if i>0:
				line(x-8.-2.*j,y-42,x,y-23,PAPER,1.87)
				line(x-8.-2.*j,y-29,x,y-5,MIST,1.57)
				line(x-8.-2.*j,y-18,x,y-15,MIST,1.32)

func path(points):
	u.draw_polyline(points,Color("0f2c32bf"),8.,true)
	u.draw_polyline(points,Color("92ae9e7c"),2.7,true)
	for i in range(1,points.size(),2):
		var p=points[i]
		u.draw_line(p+Vector2(1,5),points[i-1]+Vector2(-1,4),Color("bdb69048"),1.33,true)

func wires(x,y,end_x,end_y):
	for j in 4:
		var k=j/3.
		var a=lerpf(x,end_x,k)
		var b=lerpf(y,end_y,k)+sin(k*PI)*4.
		line(a,b,a-3,b-77,BLUE,2.4)
		line(a-14,b-70,a+13,b-71,BLUE,2.21)
		for s in [-1,1]:
			line(a+s*8,b-74,a+s*8,b-69,MIST,2.1)
			if j==3:continue
			var pts=PackedVector2Array()
			for i in 12:
				var u0=i/11.
				pts.append(Vector2(a+(end_x-x)/3.*u0+s*8-1.,b-74+9.*sin(u0*PI)+(end_y-y)/3.*u0+s*1.7))
			u.draw_polyline(pts,Color(BLUE,.58),1.274,true)

func tree(x,y,r,bare=false):
	var h=Vector2(x,y)
	line(x,y,x+r*.1,y-r*1.63,Color(BLUE,.781),2.)
	for j in 7:
		var s=-1 if j%2 else 1
		var b=Vector2(.07,-.45-.157*j)*r
		var end=b+Vector2(r*(.664-.049*j)*s,-.49*r)
		u.draw_line(h+b,h+end,Color(BLUE,.73),1.59,true)
		u.draw_line(h+b.lerp(end,.58),h+end+Vector2(-s*.065,-.31)*r,Color(BLUE,.61),1.19,true)
		if not bare:
			knot(x+end.x,y+end.y,.4*r,Color("46675fa4"))
			u.draw_arc(h+end,r*.39,PI+.26,TAU,11,Color(BLUE,.69),1.16,true)

func smoke(x,y):
	for j in 3:
		var q=PackedVector2Array()
		for k in 16:
			q.append(Vector2(x+j*3+sin(k*.48+t*1.739+j*.72)*5-k*1.54,y-k*3.187))
		u.draw_polyline(q,Color(PAPER,.117+.088*sin(j+t)),2.+.4*j,true)

func house(x,y,w,h,light=true,white=false):
	var b=Vector2(x,y)
	flat([0,-h,w,-h,w,0,0,0],Color("253e43"),b)
	flat([w,-h,w+16,-h-9,w+16,-8,w,0],Color("1e3538"),b)
	strokes([0,-h,0,0,w,0,w,-h,w+16,-h-9,w+16,-8,w,0],Color(BLUE,.84),1.87,b)
	var e=Vector2(0,-h)
	flat([-9,3,16,-16,w+3,-16,w+12,2],Color("416066"),b+e)
	strokes([-9,4,16,-16,w+3,-16,w+18,-3,w+5,4,-8,4],PAPER if white else BLUE,2.24,b+e)
	for i in int(w/7.49):
		line(x+3.+7.57*i,y-h+3.,x+19.+7.06*i,y-h-15.,Color(PAPER,.21),1.35)
	if white:line(x+14,y-h-14,x+w+2,y-h-14,Color(CHALK,.56),4.15)
	for i in [0,1]:
		var a=x+(.118+.61*i)*w
		if light:halo(a+.085*w,y-h*.57,h*.562,LIGHT,.179)
		for side in [0,1]:
			for k in [0,1]:
				var r=Rect2(a+side*.089*w,y-.748*h+k*.197*h,.079*w,.156*h)
				u.draw_rect(r,Color(LIGHT if light else BLUE,.75 if light else .33))
	line(x+w*.422,y,x+w*.422,y-h*.714,BLUE,1.58)
	line(x+w*.609,y,x+w*.609,y-h*.714,BLUE,1.69)
	line(x+w*.431,y-h*.683,x+w*.592,y-h*.683,BLUE,1.48)
	if white:
		for i in [-1,1]:line(x+w*(.514+i*.129),y-4.,x+w*(.516+i*.127),y-h*.714,MADDER,4.11)
		line(x+w*.431,y-h*.805,x+w*.608,y-h*.805,MADDER,4.26)

func courtyard():
	tree(111,302,48.,true)
	tree(177,310,31.,true)
	wires(53,302,267,304)
	house(205.,334.,169.,62.,true,true)
	house(329.,368.,92.,48.,false,true)
	house(110.,337.,71.,39.,false,true)
	line(243,260,243,235,BLUE,7.)
	smoke(242,232)
	strokes([161,378,202,349,271,349,327,378,421,378],Color(PAPER,.56),2.83)
	# A pair of arms reaching out of the snow.
	var mid=220
	knot(mid,385,19,Color("98ada7"))
	knot(mid,359,14,Color("b6c3b7"))
	for i in [-1,1]:
		knot(mid+i*5,357,1.77,DEEP)
		line(mid+i*7,378,mid+i*37,360,Color("c3b39c"),2.31)
		line(mid+i*32,365,mid+i*34,355,Color("c3b39c"),1.65)
	flat([204,350,214,339,229,340,232,352],MADDER)
	line(207,372,234,372,MADDER,3.6)
	line(227,374,236,384,MADDER,3.4)
	for i in range(8):
		var x=64.+i*53.
		var y=436.-i*1.74
		line(x,y,x+29.+14.2*sin(i*1.4),y-4.,Color(BLUE,.29),2.)
	# Whitewashed brick and the two lanterns under the eaves.
	strokes([290,481,288,422,356,422,357,481],BLUE,2.74)
	strokes([280,426,296,412,348,411,368,426,280,426],CHALK,2.05)
	for x in [282.,369.]:
		line(x,424,x,433,PAPER,1.1)
		halo(x,438,26.,LIGHT,.17)
		knot(x,438,7.,MADDER)
		line(x,445,x,454,MADDER,1.78)
	for i in 10:
		var s=1. if i%2 else -1.
		var x=316-12+i*1.9+s*7
		var y=471.-i*2.7
		line(x,y,x+s*4,y-8.7-sin(t*4.+i)*5.,Color(LIGHT,.71),3.17)
	halo(316,465,45.,LIGHT,.24)
	line(287,481,379,484,BLUE,2.02)

func beds():
	# Trellis, pumpkins and a pair of cans tied with coarse cotton.
	for j in range(6):
		var x=472+31*j
		var y=367-8*j
		strokes([x,y,x+4,y-56,x+23,y-3],Color(BLUE,.9),2.)
		for k in 4:
			var a=x+8+j%2*7
			var b=y-12*k-7
			line(a,b,a+7*sin(k),b-8,Color("9bac70"),3.)
			knot(a-4,b,3.471,Color("87a393"))
			if (k+j)%4==1:knot(a,b,3.,Color("eab682"))
		line(x-12,y-53,x+23,y-62,Color("c3bf99"),1.41)
	for row in 3:
		var x=611.+23*row
		for i in 7:
			var y=349.+i*4.47-8*row
			knot(x-10*i,y,5.63,Color("637b69"))
			u.draw_arc(Vector2(x-10*i,y),5.038,PI+.2,TAU,9,Color(PAPER,.51),1.22,true)
	tree(477,342,36.)
	for i in 4:line(485.+i*32.,399.+i*3,509.+i*32.,391.+i*3,Color(BLUE,.33),1.25)
	strokes([495,436,527,453,579,460,637,448,668,432],Color(CHALK,.69),1.28)
	for x in [491.,669.]:
		u.draw_rect(Rect2(x-6,421,13,20),SPRUCE)
		u.draw_rect(Rect2(x-6,421,13,20),Color(BLUE,.89),false,1.484)
		line(x-5,427,x+4,426,LIGHT,3.24)

func steps():
	for k in 21:
		var s=k/21.
		var x=695.+s*42.+18.*sin(s*5.)
		var z=356.-116.*s
		line(x,z,x+32.-s*19.,z-2.,Color(BLUE,.614),2.15)
	tree(702,253,21.6)
	tree(817,268,28.)
	strokes([711,251,736,219,786,220,811,248],BLUE,2.2)
	for x in [737.,754.,771.,784.]:line(x,230,x,249.,MADDER,3.34)
	flat([718,219,734,220,762,205,784,219,807,215,795,226,730,226],Color("466667"))
	strokes([718,217,734,220,762,205,784,219,807,215],PAPER,2.12)
	line(720,249,795,249,BLUE,1.91)
	line(752,238,769,239,Color(LIGHT,.91),5.79)
	halo(760,238,22.,LIGHT,.127)
	for k in range(11):
		var a=772.+k*17.
		var b=299.+8.*sin(k*.58)
		line(a,b,a+4,b-27.-6*cos(k*1.6),SPRUCE,3.88)
		line(a,b-12,a-8,b-17,BLUE,1.41)

func shops():
	wires(971.,369.,1358.,320.)
	tree(1248,352,49.)
	tree(1332,354,38.)
	house(1012.,394.,86.,58.)
	house(1113.,383.,86.,58.)
	house(1213.,382.,85.,72.,false)
	smoke(1024,317)
	smoke(1045,314)
	for k in 3:
		var above=Vector2(1054.+101*k,331.-k*12.)
		u.draw_rect(Rect2(above-Vector2(39,8),Vector2(83,22)),Color("294148"))
		ink(["豆 腐","月 饼","中 医"][k],above.x,above.y+10,17,Color(PAPER,.88),1,75)
		line(above.x-49,above.y+22,above.x+44,above.y+20,Color(MADDER,.77),3.)
	for i in range(3):knot(1305.+5.*sin(i*3.03),356.+8*i,7.,Color("73967b"))
	strokes([1287,370,1316,369,1311,384,1293,384,1287,370],BLUE,2.)
	knot(1305,350,5.,Color(MADDER,.91))
	knot(1297,357,4.,MADDER)
	for k in 13:line(981.+29*k,432.+11.*sin(.37*k),986.+29*k,430.+11.*sin(.37*k),Color(BLUE,.37),2.8)

func garden_hill():
	for k in 10:
		var pts=PackedVector2Array()
		for i in range(34):
			var x=898.+i*7.94
			var y=207.+k*5.84+18.*sin(.167*i)+3.3*sin(i*.31)-1.317*i
			pts.append(Vector2(x,y))
		u.draw_polyline(pts,Color(BLUE,.197),1.21,true)
	for i in 11:
		var x=1053.+12.*i
		var y=219.-13.*sin(i*.314)
		line(x,y,x+2.,y-18.,Color("b5bc8b"),1.28)
		for j in [-1,1]:line(x,y-7.,x+7.*j,y-11,Color(BLUE,.64),1.84)
	for i in [0,1]:
		ring(970.+42*i,216.,11.,BLUE,2.75)
		knot(970.+42*i,216.,3.,BLUE)
	strokes([944,186,994,185,994,203,944,204,944,185,944,203,1007,203,1003,179,1014,203,1029,209],PAPER,2.51)
	line(953,190,970,189,Color(MADDER,.83),11.)
	smoke(1046,222)
	for i in range(7):
		knot(1033+4*i,217.+2.*sin(i),2.94,Color(LIGHT,.694))
	tree(1041,184,29.)

func coach():
	for j in 7:
		var x=947.+19.85*j
		var y=542.+sin(2*j)*11.
		line(x,y,x+3.,y-39.,Color(BLUE,.87),1.88)
		line(x+2.,y-18,x-7.,y-23,BLUE,2.64)
		ring(x+4.,y-43.,6.91,LIGHT,1.62)
		knot(x+4.,y-43.,3.81,Color(MADDER,.63))
	var b=Vector2(1104,491)
	for x in [1137,1249]:
		knot(x,545,12.,DEEP)
		ring(x,545,11.,BLUE,2.64)
		knot(x,545,4.,MIST)
	flat([-2,48,1,5,8,0,146,1,161,6,174,31,177,51,0,52],SPRUCE,b)
	strokes([-1,51,1,5,8,0,146,1,161,6,174,31,177,51,0,52],Color(PAPER,.92),2.59,b)
	for i in 7:
		var x=1112.+20.*i
		u.draw_rect(Rect2(x,501.,16.,19.),Color(BLUE if i<5 else LIGHT,.59))
		line(x,508.,x+16,508,SPRUCE,1.52)
	strokes([1258,502,1264,525,1278,526],PAPER)
	line(1105,531,1244,531,MADDER,4.32)
	knot(1277,535,3.72,LIGHT)
	halo(1279,535,21.,LIGHT,.16)
	line(1317,547,1317,471,BLUE,2.54)
	u.draw_rect(Rect2(1294,457,49,33),SPRUCE)
	u.draw_rect(Rect2(1294,457,49,33),PAPER,false,1.61,true)
	ink("河湾",1318,480,18,CHALK,1,42)
	line(900,562,1364,555,Color(PAPER,.66),1.46)

# Colour is built up with broken strokes. The figures repeat at the foot
# of the bridge and in the margin of the paper, from opposite directions.
func child(x,y,s,girl):
	var base=Vector2(x,y)
	var some=Color("a65f4d") if girl else Color("557982")
	var off=sin(t*.986)*.67*(1 if girl else -1)
	line(x-4*s,y+2*s,x+9*s,y+3*s,Color(DEEP,.43),3.8*s)
	for j in [-1,1]:
		line(x+j*1.9*s,y-10*s,x+j*2.4*s,y,SPRUCE,3.1*s)
		line(x+j*2.4*s,y,x+(3.4+j*2.4)*s,y,BLUE,1.82*s)
	flat([-5*s,-7*s,-4*s,-19*s,3*s,-20*s,6*s,-7*s],some,base)
	line(x-3*s,y-20*s,x+3*s,y-19*s,CHALK,1.7*s)
	line(x-2*s,y-16*s,x+7*s,y-(12+off)*s,BLUE,2.4*s)
	knot(x+.79*s,y-23*s,4.071*s,Color("d9bf99"))
	u.draw_arc(base+Vector2(0,-23)*s,3.532*s,PI*.76,TAU+.177,10,INK,4.17*s,true)
	if girl:
		line(x-4*s,y-23*s,x-5*s,y-17*s,INK,3.*s)
		line(x-2*s,y-25*s,x+.3*s,y-26*s,LIGHT,1.88*s)
	else:u.draw_rect(Rect2(base+Vector2(-6,-17)*s,Vector2(4.4,8.7)*s),Color("ac8c6b"))

func puppy(x,y):
	var fur=Color("bc966c")
	for j in [-1,1]:
		line(x+j*5,y-7,x+j*5-1,y,fur,2.42)
		line(x+j*5+2,y-7,x+j*5+1,y-1,fur,1.83)
	strokes([0,0,5,0,8,1,16,1,22,-5],fur,6.2,Vector2(x-8,y-9))
	knot(x+8,y-14,4.51,fur)
	knot(x+6,y-14,2.51,Color("816251"))
	knot(x+14,y-15,1.86,DEEP)
	var k=sin(t*9.21)
	strokes([-7,-9,-13,-11,-14+k*2,-16,-11+k*4,-20],fur,2.948,Vector2(x,y))

func underpass():
	# A second, far older bridge. Sitting kids, dangling shoes and the
	# ribbon in the wind are small enough to fit between the two seasons.
	for j in range(3):
		var x=81.+76.*j
		strokes([x,482,x+1,516,x+11,521,x+12,483],Color(MIST,.74),3.24)
		strokes([x-2,519,x+18,520,x+31,519],Color(BLUE,.53),1.46)
	for j in range(9):
		var x=59.+24.*j
		line(x,473,x,487,MIST,2.7)
	line(57,473,251,473,Color(BLUE,.76),2.25)
	line(49,485,260,485,Color(SPRUCE,.97),11.)
	line(49,480,260,480,Color(CHALK,.94),2.46)
	line(51,490,258,490,Color(MIST,.636),1.86)
	for j in 2:
		var x=123.+27.*j
		var dx=cos(t*2.51+j)*4.84
		knot(x,456,6.,PAPER)
		knot(x-.66,453,5.71,DEEP)
		strokes([x-9,476,x-7,466,x,461,x+7,466,x+9,478],PAPER,2.77)
		flat([x-7,467,x,459,x+6,464,x+8,479,x-6,481],MADDER if j==0 else BLUE)
		for s in [-1,1]:
			strokes([x+4*s,478,x+4*s,486,x+4*s+dx*s,499],PAPER,3.36)
			line(x+4*s+dx*s,499,x+4*s+dx*s+s*4.2,500,LIGHT,2.97)
	var a=sin(t*3.21)*3.4
	strokes([202,471,200,463,211,448+a,222,462,212,476,200,463,221,462],MADDER,2.43)
	strokes([212,476,216,488,210+a,498,216+a,510],MADDER,1.718)
	strokes([76,515,88,507,97,512,99,522,111,521,118,516,128,524],MIST,2.24)
	for j in 3:
		line(160+16*j,522-2*j,167+15*j,521-2*j,MIST,1.868)


func factory():
	# Beyond the switchback on the north side of the valley.
	path(PackedVector2Array([Vector2(984,222),Vector2(1087,214),Vector2(1114,179),Vector2(1268,172)]))
	flat([1135,175,1141,131,1236,129,1237,172],Color("243d45"))
	strokes([1135,175,1141,131,1236,129,1237,172,1135,175],BLUE,1.86)
	for j in 3:
		for k in 6:
			var x=1147.+k*14
			var y=137.+j*12
			line(x,y,x+7.,y,Color(BLUE,.56) if (k!=2 or j>0) else LIGHT,6.)
	for j in 3:line(1138,147.+j*11.,1237,144.+j*11.,Color(PAPER,.38),1.12)
	flat([1255,110,1306,110,1303,136,1290,145,1290,171,1266,172,1267,145,1255,138],SPRUCE)
	strokes([1266,172,1267,145,1255,137,1254,110,1306,108,1303,137,1290,145,1290,171],PAPER,1.37)
	strokes([1253,108,1264,102,1298,102,1307,109,1253,108],BLUE,1.74)
	line(1255,131,1303,129,Color(PAPER,.45))
	for j in 6:line(1264,145+j*4,1272,145+j*4,BLUE,1.02)
	for j in [1116,1129,1329,1344]:tree(j,175.,33.+.03*j-24.,true)
	for j in 22:
		var x=1117.+fmod(43.*j+10.*sin(t+j),241.)
		var y=107.+fmod(16.*t+19.*j,71.)
		knot(x,y,1.54,Color(PAPER,.5))

func house_number_six():
	# Pencil lines double as a trellis and the two pages of the family album.
	var x=522.
	var y=218.
	for i in 6:
		strokes([x+11*i-12,y-17,x+11*i-21,y+4],Color(PAPER,.622),1.97)
	strokes([489,222,599,222,596,226,486,226,499,203,602,202,599,222],Color(PAPER,.836),2.16)
	for a in [495.,584.]:line(a,226.,a+2.,268.,Color(BLUE,.83),3.222)
	for i in 31:
		var at=462.+4.447*i
		var h=213.+4.81*sin(i*2.246)
		knot(at+13.,h,4.1+2.*sin(i),Color("83936b",.875))
	for k in 3:
		var s=501.+36.13*k
		for j in 6:
			knot(s+float(j%3)*5.625,224.+5.*floorf(j/3.)+sin(k),3.166,Color("bfac76"))
		knot(s+4.432,234.,2.87,MADDER)
	strokes([533,259,534,242,549,240,549,263,553,240,569,243,566,259,553,262,533,259],Color(LIGHT,.907),2.03)
	line(502,267,594,266,Color(BLUE,.659),2.96)
	strokes([501,268,478,294,464,297,460,323],Color(PAPER,.433),1.568)

func road_map():
	hills()
	path(PackedVector2Array([Vector2(42,418),Vector2(171,414),Vector2(258,413),Vector2(323,457),Vector2(417,460),Vector2(534,476),Vector2(619,473),Vector2(691,496)]))
	path(PackedVector2Array([Vector2(413,461),Vector2(449,398),Vector2(449,344),Vector2(576,278),Vector2(705,306),Vector2(783,268),Vector2(887,258),Vector2(969,222)]))
	path(PackedVector2Array([Vector2(620,473),Vector2(848,385),Vector2(969,418),Vector2(1148,406),Vector2(1367,406)]))
	path(PackedVector2Array([Vector2(716,562),Vector2(879,557),Vector2(1092,556),Vector2(1383,563)]))
	water()
	for i in 7:tree(29.+22*i,359.+sin(i*.734)*35,56.-3.*i,true)
	for i in 6:tree(757.+19*i,372.-i*4.23,20.+5.*sin(i*.917),false)
	courtyard()
	steps()
	beds()
	garden_hill()
	house_number_six()
	shops()
	# A knot on the package marks the evening that follows the summer street.
	strokes([1083,402,1064,429,1043,432,1007,425,1001,451],Color(MADDER,.68),1.81)
	var flap=Vector2(997,463)
	flat([-23,-12,12,-17,23,-9,23,10,-7,15,-23,8],Color("d4a86e"),flap)
	flat([-23,-12,-7,-6,-7,15,-23,8],Color("917154"),flap)
	strokes([-9,-14,5,-9,5,13,6,-9,14,-14],MADDER,2.58,flap)
	strokes([-16,10,-16,-9,16,-13],MADDER,2.,flap)
	knot(999.,453.,4.,MADDER)
	factory()
	coach()
	# A little folding camera hangs off the road home.
	var camera=Vector2(830,582)
	strokes([823,552,837,551,855,574],Color(PAPER,.47),1.86)
	flat([-28,-12,-18,-12,-15,-19,-6,-18,-3,-13,23,-15,25,16,-27,18],Color("839794"),camera)
	flat([-23,-8,21,-11,22,13,-22,15],DEEP,camera)
	u.draw_circle(camera+Vector2(6,2),12.,PAPER)
	u.draw_circle(camera+Vector2(6,2),8.7,DEEP)
	u.draw_circle(camera+Vector2(8,-1),2.2,BLUE)
	strokes([-21,-4,-12,-5],MADDER,4.,camera)
	child(639,485,1.51,false)
	child(657,485,1.451,true)
	puppy(606,481)
	underpass()
	u.draw_set_transform_matrix(basis*Transform2D(.0,Vector2.ONE*.817,.0,Vector2(77,111)))
	lantern.facade(self)
	u.draw_set_transform_matrix(basis)
	for i in range(21):
		var x=838.+i*7.77
		line(x,533.+sin(i)*5.,x+sin(i)*7.,503.+21.*sin(i*.29),Color(BLUE,.317),2.11)

func corner_hit(i,a):
	var end=a.TITLE[i].length()*(16 if i==a.idx else 15)
	return Rect2(LOC[i]+Vector2(end-2,-53),Vector2(45,52))

func corner(p,lit):
	var c=LIGHT if lit else Color("dcb787")
	var shift=sin(t*2.38)*1.41 if lit else .0
	var at=p+Vector2(0,shift)
	flat([-10,-11,7,-13,13,-8,11,12,-8,10],Color(DEEP,.786),at+Vector2(2,3))
	flat([-10,-11,6,-13,13,-7,11,11,-8,10],c,at)
	flat([5,-13,4,-5,13,-7],MADDER,at)
	strokes([-5,-1,7,0,1,0,-5,0,-4,5,4,6],Color("784c3e"),1.23,at)

func badge(i,a,p):
	var pos=LOC[i]
	var over=hit(i).has_point(p)
	var selected=a.idx==i
	var visited=a.DAYS[i] in a.memory.get("lane_visits",[])
	var accent=LIGHT if selected else CHALK
	var label=a.TITLE[i]
	var gap=32. if selected else 29.
	var w=gap*label.length()
	var c=pos.x-w*.5
	var y=pos.y
	if selected:
		halo(pos.x,y-13.,85,LIGHT,.075)
		u.draw_arc(Vector2(c-19,y-11),15.+sin(t*2.75)*2.,.59,TAU+.235,29,LIGHT,2.463,true)
		strokes([c-2,y+8,c+w*.774,y+6,c+w+7,y+4,c+w*.735,y+11],Color(LIGHT,.87),1.84)
	elif over:line(c,y+5,c+w,y+4,PAPER,1.84)
	if visited:knot(c-19,y-11,10.18,Color(MADDER,.883))
	if i==a.stand:line(c-25,y+8,c-12,y+7,MADDER,2.42)
	ink(a.shortcut(i),c-19,y-5,19,accent if selected or visited else BLUE,1,23,d.mono)
	d.print_ink(u,label,pos,gap,accent,d.hand,1,5)
	if a.folded(i):
		var area=corner_hit(i,a)
		corner(area.get_center(),area.has_point(p) or selected and a.fold>=0)

func stable_page(dye):
	var warm=source.patch_warm=="flower"
	var m=Vector2(1036,534)
	for a in 4:
		var x=m.x-166+a*112.
		line(x-26,478,x+6,591,Color(dye,.49),1.9)
	for a in 3:line(799,491.+a*44,1241,478.+a*44,Color(dye,.42),1.6)
	strokes([-154,17,-127,-11,-89,-16,-73,1,-91,31,-118,33,-153,28,-154,17],INK,2.94,m)
	for j in 3:strokes([-147+16*j,20,-143+16*j,29,-143+16*j,33],dye,2.11,m)
	for j in 5:
		var a=TAU*j/5.
		ring(1149.+cos(a)*17.,537.+sin(a)*14.,11.,Color("934338"),2.64)
	strokes([126,8,161,19,170,13,184,19,176,22],Color("934338"),1.82,m)
	var egg=m+Vector2(76 if warm else -55,4.)
	flat([-18,2,-12,-19,-4,-23,9,-16,15,-2,16,4,11,16,4,21,-12,17],Color("e9d9ad"),egg)
	strokes([-18,2,-12,-19,-4,-23,9,-16,15,-2,16,4,11,16,4,21,-12,17,-18,2],INK,2.77,egg)
	if source.patch_light:knot(egg.x+5,egg.y-9,3.7,dye)
	d.print_ink(u,"我和妹妹挑了同一个地方。" if warm else "妹妹搁那头。我搁这头。",Vector2(1035,641),25,dye,d.hand,1)

func vine_page(dye):
	var shares=source.get("peach_portions",[])
	var ink=Color(INK,.887)
	var blue=Color("376264")
	var total=3 if source.has("peach_mug") else 2
	for i in total:
		var x=1032.+(i-.5*(total-1))*151.
		var r=31. if i==2 else 51.
		var label=["小满","我","吴秋兰"][i]
		if i==2:ring(x+34.,557.,13.,ink,2.93)
		for j in [1.,2.]:ring(x+j,552.-j,r,Color(blue,.737),1.7)
		d.print_ink(u,label,Vector2(x,636),24,dye,d.hand,1)
		var n=shares.count(i)
		for j in range(n):
			var a=TAU*j/n+.07
			var m=.0 if n==1 else 25.
			var v=Vector2(x+cos(a)*m,551.+sin(a)*m)
			flat([-16,-7,-4,-2,5,-1,14,-8,8,7,-1,10,-11,5],Color("c9873c"),v)
			strokes([-14,-7,-5,-1,4,-1,12,-7],Color("974427"),1.8,v)
	if shares.is_empty():d.print_ink(u,"勺子还没动。",Vector2(1027,464),24,INK,d.hand,1)

func batch_page(dye):
	var tag=source.get("batch_for","")
	var knot_side=source.get("batch_knot","")
	var color=source.get("batch_gold",[])
	# An unfolded grease stain from the actual tins. Front and back edges
	# keep their different browning, even in a saved print.
	var open=package_back or tag==""
	if open and color.size()==24:
		for j in 2:
			var x=817.+233.*j
			flat([x-21,443,x+192,440,x+187,582,x-19,585],Color("976d4227"))
			strokes([x-22,577,x-18,446,x+189,443,x+188,581,x-20,580],Color(INK,.627),1.62)
			for i in 6:
				var centre=Vector2(x+25+(i%3)*58.,481.+floori(i/3.)*64.)
				for k in 2:
					var value=color[j*12+i*2+k]*.001
					var tone=Color("d7b77c").lerp(Color("733f23"),smoothstep(.25,.92,value))
					var arc=PackedVector2Array([centre])
					for h in 25:
						var a=PI*(h/24.+1-k)
						arc.append(centre+Vector2(cos(a),sin(a))*(24.17+1.88*sin(a*16.)))
					u.draw_colored_polygon(arc,tone)
				ring(centre.x,centre.y,17.5,Color("6747349a"),1.44)
				for m in 5:
					var angle=TAU*m/5.
					var tip=centre+Vector2(cos(angle),sin(angle))*10.
					ring(tip.x,tip.y,5.,Color("674734b2"),1.48)
	elif tag!="":
		flat([837,462,1211,443,1224,557,844,583],Color("5b3c2a30"))
		flat([829,453,1207,437,1216,552,838,575],Color("dad2b8"))
		strokes([853,537,1199,517],Color("b28f72"),1.341)
		strokes([844,465,1191,448],Color("ae6c55"),1.074)
		var rows=preload("res://scripts/world/tying_table.gd").ADDRESS[tag]
		for n in rows.size():
			var centre=n==1
			var yy=518 if rows.size()==1 else 484+n*32
			d.print_ink(u,rows[n],Vector2(1024+n*2,yy),38 if rows.size()==1 else 28,
				Color("854b3a") if centre else Color("394c5b"),d.hand,1,2,294)
		if knot_side!="":
			var y=451. if knot_side=="top" else 565.
			strokes([807,y+5,910,y+2,994,y-1,1092,y-5,1230,y-12],Color("904338"),2.89)
			strokes([874,y+4,847,y-23,837,y-13,851,y+4,894,y-14,910,y-9,874,y+4,906,y+25],Color("9e493a"),2.73)
	else:
		d.print_ink(u,"天黑前，赶上了最后一炉。",Vector2(1028,516),26,INK,d.hand,1)
	var phrase="给你留了一块。" if tag=="" else ("她说，再大声点儿。" if tag=="me" else "三个名字挤在同一张领条上。")
	if not printing and tag!="" and not color.is_empty():phrase="Z    看看烤盘" if not open else "Z    翻回纸条"
	elif open and color.size()==24:phrase="左边那盘在下层。"
	d.print_ink(u,phrase,Vector2(1029,635),26,dye,d.hand,1,0,524)

func fire_page(dye):
	var mark=source.yard_glow
	var hand=preload("res://scripts/play/light_writing.gd")
	var one=mark[1]
	var two=hand.answer(mark[0],one)
	var box=Rect2(840,456,366,156)
	var v=4. if printing else ember_time
	var first=clampf(v*.55,.0,1.)
	var second=clampf((v-2.)*.55,.0,1.)
	hand.trace(u,one,box,Color("385770"),2.76,second if mark[0] else first)
	hand.trace(u,two,box,Color("9f462d"),2.53,first if mark[0] else second)
	d.print_ink(u,"妹妹先画" if mark[0] else "我先画",Vector2(793,649),23,INK,d.hand)
	d.print_ink(u,"蓝的归我，红的归她。" if printing else "Z    再亮一回",Vector2(1265,649),24,dye,d.hand,2)

func letter_page(a,p):
	u.draw_rect(Rect2(-104,-104,1648,1018),Color("102129b9"))
	flat([75,106,736,86,1364,110,1344,719,709,697,90,722],Color("0f1a20b5"))
	flat([63,101,716,77,1339,95,1329,705,713,687,83,708],Color("d5ceae"))
	flat([713,77,1339,95,1329,705,710,687],Color("cbc6a9"))
	u.draw_texture_rect(u.grain,Rect2(84,107,1230,578),true,Color("8769480f"))
	for j in 10:
		line(702+j,80,700+j,687,Color(INK,.005+.012*j),1.35)
		line(713+j,80,710+j,687,Color(CHALK,.241-.021*j),1.65)
	for j in range(9):
		var z=142.+j*62.
		line(78,z,80,z+19.,Color("b7ab8f"),1.56)
		knot(105.,z,3.924,Color("a09c85"))
		knot(105.,z-.88,3.,Color("78827b"))
		line(73,z-3.5,104.,z,Color("756f64"),2.47)
		line(73,z-4.2,104.,z-1.,Color("bdb096"),1.17)
	line(120,181,660,178,Color("a0544c73"),1.882)
	line(120,185,660,182,Color("a0544c52"),1.038)
	flat([1270,703,1328,643,1351,671,1337,708],Color("142326"))
	flat([1270,703,1328,643,1279,650],Color("f0ddbd"))
	line(1279,650,1322,645,Color("aba18a"),1.748)
	var section=leaves[page]
	var dye=Color("865332") if a.viewing else (Color("316065") if a.cover==0 else Color("894630"))
	var offset=sin(flick*PI)*18.2
	d.print_ink(u,section.title,Vector2(125+offset,164),46,INK,d.hand,0,0,383)
	d.print_ink(u,section.sub,Vector2(654,161),24,dye,d.hand,2,0,151)
	# A line of room around each note, and a little room for a new one.
	for j in 7:
		var y=235.+56.3*j
		line(118,y+10.,657,y+9.,Color("7e8b7853"),1.44)
		if j>=section.rows.size():continue
		d.print_ink(u,section.rows[j],Vector2(121+offset*.47,y-1.),27 if not u.large else 31,INK,d.hand,0,0,529)
	for j in leaves.size():
		var x=545.+minf(14.4,218./maxi(1,leaves.size()))*(j-(leaves.size()-1)*.5)
		knot(x,665.-.27*j,3.8 if j==page else 2.29,dye if j==page else Color(dye,.39))
	d.print_ink(u,section.get("writer","陈小满" if section.key=="dawn" else "远然")+"　·　"+a.tab_name(),Vector2(118,666),22,dye,d.hand)
	var stamp="夹在第 %d 页"%(page+1)
	d.print_ink(u,stamp,Vector2(1278,148),23,dye,d.hand,2)
	d.print_ink(u,("夏　"+("七月三十" if source.has("north_shift") else "七月廿七") if section.key=="vine" and source.get("photo_for")=="glass" else "夏　"+north_date if section.key not in ["tube","post","ember","snow","empty","hill","creek","white","loft","dawn","package","lamp","stable"] else {"tube":"开　春","post":"回 来 听 见 的","ember":"年 三 十","snow":"年 三 十","empty":"北 巷","hill":"那 一 年","creek":"小 时 候","white":"后 来","loft":"元 旦","dawn":"一 九 九 二","package":"八 月 十 四","lamp":"九 月 廿 一","stable":"那 一 天"}[section.key]),Vector2(766,145),22,dye,d.hand)
	var when=t if not printing else 1.884
	if section.key=="prints":contact.draw(self,p,dye)
	elif section.key=="tube" and remembered:
		var points=PackedVector2Array()
		var coords=PackedVector2Array()
		for j in 64:
			var corner=Vector2.from_angle(j*TAU/64.)
			points.append(Vector2(1026,292)+corner*147.)
			coords.append(Vector2(.5,.5)+corner*.493)
		u.draw_colored_polygon(points,Color.WHITE,coords,remembered)
		for j in 2:u.draw_arc(Vector2(1026+j,292-j),149.+4.*j,-1.6,.97*TAU,72,Color(INK,.84-.37*j),1.81,true)
		flat([940,147,1024,128,1032,148,944,171],Color("c1a36385"))
	elif section.key=="bus" and print_card:
		flat([889,121,1162,124,1166,400,880,393],Color("513f2f37"))
		u.draw_texture_rect(print_card,Rect2(885,119,270,270),false)
		flat([872,133,916,109,924,124,880,149],Color("dcc78dae"))
		d.print_ink(u,"她在画夹上写了我的姓。" if source.husk_to=="her" else "奶奶说，这相框得挂正点。",Vector2(1032,422),25,INK,d.hand,1)
	else:
		pen.chalk(u,section.sketch,basis,when,Vector2(811+offset,202),1.208)
		d.print_ink(u,section.aside,Vector2(1034,411),26,dye,d.hand,1,0,516)
	if section.key=="vine":vine_page(dye)
	elif section.key=="lamp":lantern.draw(self,dye)
	elif section.key=="stable":stable_page(dye)
	elif section.key=="prints":pass
	elif section.key=="tube":tube_page(p,dye)
	elif section.key=="post":word_page(a,p,dye,section)
	elif section.key=="ember":fire_page(dye)
	elif section.key=="package":batch_page(dye)
	elif section.key=="grove" and source.has("grove_moves"):
		pits.draw(self,dye)
	elif section.key=="dawn":
		var hits=source.get("bean_song",[])
		if hits.is_empty():
			d.print_ink(u,"窗洞只够伸出一片叶子。",Vector2(1028,553),26,INK,d.hand,1)
		else:
			var width=0.
			for hit in hits:width+=hit[1]*.102
			var cursor=1022.-width*.5
			line(787,501,1264,501,Color(INK,.24),1.7)
			for hit in hits:
				cursor+=hit[1]*.102
				var y=504-10.*hit[0]
				knot(cursor,y,5.88,INK)
				knot(cursor+6,545.-10.*mini(3,hit[0]),4.59,dye)
				line(cursor,y+6.,cursor+6.,539.-10.*mini(3,hit[0]),Color(dye,.27),1.41)
			d.print_ink(u,"小满吹" if printing else "Z   小满吹",Vector2(906,586),27,INK,d.hand,1)
			d.print_ink(u,"秋兰回" if printing else "X   秋兰回",Vector2(1142,586),27,dye,d.hand,1)
			d.print_ink(u,"她那边晚了半口气。",Vector2(1026,649),23,INK,d.hand,1)
	elif section.key=="loft":
		var rhythm=source.get("loft_rhythm",[])
		var show=source.has("loft_page")
		var row="翻翻《借一天》" if show else "窗台上，少了两页的小人书。"
		if show and not printing:row="V   "+row
		d.print_ink(u,row,Vector2(1022,496),29,dye if show and PLAY.has_point(p) else INK,d.hand,1)
		if rhythm.is_empty():
			d.print_ink(u,"她姥姥听见勺子响，才来开门。",Vector2(1032,592),24,dye,d.hand,1)
		else:
			for i in rhythm.size():
				var id=rhythm[i][0]
				var x=795+466.*i/maxi(1,rhythm.size()-1)
				var y=574.-2.6*preload("res://scripts/audio/banister.gd").LADDER[id]
				line(x,y-3.,x,591.,Color(INK,.34),1.5)
				knot(x,y,3.4,dye if id%3==1 else INK)
			d.print_ink(u,"走过四趟楼梯" if printing else "Z   再走一趟",Vector2(1250,637),24,dye,d.hand,2)
	elif taps(a):
		var gaps=source.lane_beats
		var tip=782.
		line(tip,545,1258,545,Color(INK,.29),1.63)
		for i in gaps.size():
			tip+=416.*gaps[i]/float(maxi(1,gaps.reduce(func(left,right):return left+right)))
			knot(tip,545.,7.,dye)
			line(tip+5.,540,tip+6.,491,Color(INK,.61),2.3)
		d.print_ink(u,"筷子在这头，饭盒在那头。",Vector2(1016,596),27,INK,d.hand,1)
		if not printing:d.print_ink(u,"Z　再听一遍",Vector2(1016,646),23,dye,d.hand,1)
	elif photo:
		var name=clip_names[film_slot]
		var at=Vector2(768,455)
		flat([766,458,1114,453,1112,658,765,666],Color("423b2d4e"))
		u.draw_rect(Rect2(at,Vector2(341,197)),Color("efe8d5"))
		u.draw_texture_rect(photo,Rect2(at+Vector2(7,7),Vector2(327,183)),false)
		flat([744,483,794,439,810,457,758,500],Color("e1cd98a6"))
		flat([1082,652,1122,609,1132,631,1097,664],Color("cfba8196"))
		line(1126,517,1283,515,Color(INK,.242),1.52)
		d.print_ink(u,Film.SUBJECTS.get(name,"多出来的夜里"),Vector2(1126,504),25,dye,d.hand,0,0,169)
		if printing:
			d.print_ink(u,summer,Vector2(1126,561),20,INK,d.mono,0,0,156)
			d.print_ink(u,"录了三秒",Vector2(1126,604),24,INK,d.hand)
		else:
			d.print_ink(u,"Z　停一下" if playing else "Z　看三秒",Vector2(1128,564),24,dye if PLAY.has_point(p) else INK,d.hand)
			if clip_names.size()>1:
				d.print_ink(u,"Tab　换一段",Vector2(1128,613),23,dye if CUT.has_point(p) else INK,d.hand)
				d.print_ink(u,"%02d / %02d"%[film_slot+1,clip_names.size()],Vector2(1132,645),18,INK,d.mono)
	else:
		line(841,504,1217,509,Color(INK,.34),1.671)
		match section.key:
			"creek":
				d.print_ink(u,"再往下，水流到哪里去？",Vector2(1032,559),27,INK,d.hand,1)
				d.print_ink(u,"我也想知道。",Vector2(1203,625),24,dye,d.hand,2)
			"white":
				d.print_ink(u,"我只记得门口有条狗。",Vector2(1032,559),27,INK,d.hand,1)
				d.print_ink(u,"我记得一只鹅。",Vector2(1203,625),24,dye,d.hand,2)
			"empty":
				d.print_ink(u,"我把手绢放在靠窗的座上了。",Vector2(1005,562),26,INK,d.hand,1)
				d.print_ink(u,"小满",Vector2(1225,627),31,dye,d.hand,2)
			"bus":
				d.print_ink(u,"脚底下的东西，回家别忘了拿。",Vector2(1032,563),27,INK,d.hand,1)
				d.print_ink(u,"售票员",Vector2(1215,629),25,dye,d.hand,2)
			_:
				d.print_ink(u,"小满说，三秒钟够了。",Vector2(1034,566),27,INK,d.hand,1)
				d.print_ink(u,"河湾边按 F，举起摄像机。" if not printing else "河湾桥、老院、山坡。",Vector2(1037,622),23,INK,d.hand,1)
	if printing:return
	if not source.get("lane_notes",[]).is_empty() and leaves.size()>1:
		var reverse=current_leaf()=="post"
		var post_ink=LIGHT if LETTERS.has_point(p) else PAPER
		envelope(461.,48.,15.7,post_ink,reverse)
		ink("End   夹回去" if reverse else "End   捎句话",495,57,24,post_ink)
	var visit=a.invitation()
	if visit!="":
		var stack=a.offers()
		var note={
			"peachyard":"窗台上，给你空着一格儿。","studio":"王杰说，还机子别过夜。",
			"dorm":"三楼有电影，带糖了吗？","moonoven":"八月十四，月饼铺门口见。",
			"halfstorey":"元旦来三楼。梨给你留着。"}[visit]
		if visit=="studio":
			if source.has("photo_given"):note="相框后头有字，忘了看。"
			elif source.has("photo_roll"):note="王杰留了灯，底片还在。"
		elif visit=="dorm" and source.has("peach_jar"):note="三〇六。今晚带瓶子来。"
		elif section.key=="tube":note="元旦。"+Pipe.Reply.WHERE[subject()][2]
		if stack.size()>1:
			var hue=LIGHT if a.MORE_VISITS.has_point(p) else PAPER
			ink("R   换张    %d/%d"%[stack.find(visit)+1,stack.size()],757,57,22,hue,1,155)
			strokes([680,65,778,66,804,65],Color(hue,.54),1.28)
		var tint=LIGHT if a.NEXT_VISIT.has_point(p) else CHALK
		var where={"dorm":"去三楼","studio":"还相机","peachyard":"去小院","moonoven":"去搭炉","halfstorey":"去找她"}[visit]
		ink(note,1130,58,26,PAPER,2,272 if stack.size()>1 else 403)
		ink("回车   "+where,1329,58,25,tint,2,168)
		strokes([1189,66,1264,64,1323,66,1335,64,1326,60],Color(tint,.79),1.47)
	if not a.primary.is_empty():
		ink("B   放回夹页" if a.viewing else "B   正篇夹页",119,65,24,LIGHT if a.STUB.has_point(p) else CHALK)
	notebooks(a,p)
	if leaves.size()>1:
		ink("←",555,770,31,LIGHT if PREV.has_point(p) else PAPER,1)
		ink("%02d / %02d"%[page+1,leaves.size()],680,769,23,CHALK,1,0,d.mono)
		ink("→",803,770,31,LIGHT if NEXT.has_point(p) else PAPER,1)
	ink(cue if age>.0 else "P   收进相册",1024,769,25,LIGHT if age>.0 or KEEP.has_point(p) else CHALK,1)
	ink("F    叠起来",1338,768,28,LIGHT if a.OUT.has_point(p) else CHALK,2)

func envelope(x,y,sz,tint,opened):
	var w=sz*.84
	var h=sz*.54
	var edge=tint if opened else Color(tint,.79)
	strokes([x-w,y-h,x+w,y-h-2,x+w+1,y+h,x-w,y+h+2,x-w,y-h],edge,1.8)
	strokes([x-w,y+h,x-.25*w,y-h*.19,x+w*.32,y-h*.19,x+w,y+h],Color(edge,.55),1.38)
	if opened:
		strokes([x-w,y-h,x-.05*w,y-h*2.09,x+w,y-h-2],edge,1.5)
		flat([x-w*.81,y-h*.96,x+w*.68,y-h*1.49,x+w*.85,y-h*.02,x-w*.74,y+.26*h],Color(tint,.89))
	else:
		flat([x-w,y-h,x+w,y-h-2,x,y+h*.32],Color(edge,.96))
	knot(x,y+h*.25,sz*.115,MADDER)

func draw_strip(mouse,dye):
	if pictures.size()<2:return
	var here=subject()
	# A strip tucked under the tape on the right. Leave the punched edges
	# visible, along with the red pencil tick after the trip upstairs.
	var h=pictures.size()*46.
	flat([1208,164,1274,161,1281+h*.027,173+h,1215+h*.027,175+h],Color("53342047"))
	flat([1204,159,1272,156,1272+h*.027,170+h,1204+h*.027,173+h],Color("53473a"))
	var names=pictures.keys()
	for i in names.size():
		var box=strip_hit(i)
		var pos=box.get_center()
		var tex=pictures[names[i]]
		var hot=not printing and box.has_point(mouse)
		var pick=here==names[i]
		var radius=20.5 if hot or pick else 18.8
		for side in [-1.,1.]:
			for k in 4:
				u.draw_rect(Rect2(pos+Vector2(side*29.-1.5,k*11.-17.),Vector2(3.6,5.6)),Color("cabc9d"))
		u.draw_circle(pos,radius+1.5,Color("e8cf96") if pick or hot else Color("302a25"),true,-1,true)
		if tex:
			u.draw_texture_rect(tex,Rect2(pos-Vector2.ONE*radius,Vector2.ONE*2.*radius),false)
		else:
			ink(str(i+1),pos.x,pos.y+8.,20,PAPER,1)
		if pick or hot:
			u.draw_arc(pos,radius+2.,-.372,TAU-.41,34,MADDER if pick else LIGHT,2.9,true)
			strokes([pos.x-52.,pos.y+2.,pos.x-40.,pos.y-.6,pos.x-46.,pos.y-5.],MADDER,2.2)
		if Pipe.Reply.find_shot(source,names[i]).has("pipe_later"):
			strokes([pos.x+34.,pos.y+5.,pos.x+40.,pos.y+8.,pos.x+51.,pos.y-6.],MADDER,2.11)
	flat([1195,154,1261,148,1267,163,1198,171],Color("bc995a8f"))
	if printing:
		ink("第 %d 张"%(names.find(here)+1),1227,631,22,dye,1)
	else:
		ink("Tab   换一张",1026,649,23,dye,1)

func tube_page(p,dye):
	draw_strip(p,dye)
	var taps=Pipe.Reply.find_shot(source,subject()).pipe_taps
	if taps.is_empty():
		ink("我没敲。",1026,545,29,INK,1)
		ink("她在我眼眶上轻轻比了一个圈。" if source.has("husk_pipe") else "我爸蹲在旁边，也跟着看了半天。",1026,609,23,dye,1)
		return
	var total=.0
	for e in taps:total+=e[1]
	var pen=.0
	var scale=minf(.152,451./maxf(1.,total))
	var start=1026.-total*scale*.5
	var at=tune.get_playback_position()*1000. if is_instance_valid(tune) and tune.playing else -1.
	for k in 2:line(789,518+k*15,1266,517+k*15,Color(dye,.27),1.42)
	for e in taps:
		pen+=e[1]
		var y=524.-49.*(Pipe.Knock.PITCH[e[0]]-1.)
		var active=at>=pen and at-pen<223.
		var x=start+pen*scale
		line(x+4.,y+1.,x+6.,y-24.,INK,1.93)
		knot(x,y,7.6 if active else 4.65,MADDER if active else INK)
	if printing:
		ink("筒子拐了个弯儿，她也敲了一遍。" if source.has("husk_pipe") else "我给她留了拐弯的那一截。",1026,614,24,dye,1)
	else:
		ink("Z    我这头",900,584,25,dye if PLAY.has_point(p) and p.x<1025. else INK,1)
		ink("X    她那头" if source.has("husk_pipe") else "X    拐弯那截",1152,584,25,dye if PLAY.has_point(p) and p.x>=1025. else INK,1)

func word_page(a,p,dye,section):
	var list=source.lane_notes
	var post=a.Route.Words.WORDS[section.post]
	for j in 2:line(789.,468+j*4.,1263.,467+j*4.,Color(dye,.28),1.33)
	envelope(1026.,531.,38.,INK,true)
	ink(post[0],1026,605,28,dye,1)
	if not printing and list.size()>1:
		var prev=PLAY.has_point(p) and p.x<1025.
		var going=PLAY.has_point(p) and p.x>=1025.
		ink("X   上一句",875,543,26,dye if prev else INK,1)
		ink("Z   下一句",1171,543,26,dye if going else INK,1)
		for j in list.size():
			knot(1023.+(j-(list.size()-1)*.5)*minf(13.,396./list.size()),639.,3.88 if list[j]==section.post else 2.4,dye if list[j]==section.post else Color(dye,.37))

func notebooks(a,p):
	var hover=(a.FLAP if a.letters else a.COVER).has_point(p)
	if a.viewing:
		ink("正篇夹页",121,770,26,CHALK)
		ink("C   回"+a.BINDINGS[a.cover],316,770,24,LIGHT if hover else PAPER)
		return
	var place=Vector2(104,745) if a.letters else Vector2(552,36)
	for j in [1-a.cover,a.cover]:
		var active=j==a.cover
		var b=place+Vector2(0.,1.8*sin(t*2.11) if hover else .0) if active else place+Vector2(20.,-5.)
		var hue=Color("618a8d") if j==0 else Color("af644b")
		flat([-3,0,26,-3,32,37,1,41],DEEP,b+Vector2(2,2))
		flat([-3,0,26,-3,32,37,1,41],PAPER,b)
		flat([-4,-1,26,-4,31,35,0,39],hue,b)
		line(b.x,b.y,b.x+4,b.y+38,Color(DEEP,.68))
		flat([5,6,21,4,22,14,6,16],CHALK,b)
		line(b.x+9,b.y+10,b.x+19,b.y+9,hue,1.1)
	var x=place.x+66.
	var y=place.y+27.
	ink(a.tab_name(),x,y,26,CHALK)
	var tag="新的一本" if a.last=="" else ("写到回程" if a.memory.get("lane_round",false) else "写到"+a.TITLE[a.stand])
	if "village" in a.memory.get("lane_visits",[]):tag="七月廿九" if a.memory.has("north_shift") else "七月廿六"
	ink(tag,x+92,y-1,21,BLUE)
	ink("C   换本",x+230.,y,24,LIGHT if hover else PAPER)
	if hover:line(x+229,y+9,x+307,y+7,LIGHT,1.9)

func draw_map(a,p,can_return):
	road_map()
	if a.letters:return
	for i in LOC.size():badge(i,a,p)
	ink("回北巷",71,96,61,CHALK)
	ink("除夕 · 暑假 · 中秋 · 元旦",289,75,22,BLUE,0,228)
	line(69,115,257,109,Color(PAPER,.64),1.769)
	line(116,119,228,114,Color(PAPER,.39),1.41)
	if not a.primary.is_empty():ink("B   正篇夹页",971,64,24,LIGHT if a.EXTRA.has_point(p) else BLUE)
	ink("F   看看带回来的",1355,64,26,LIGHT if a.PAGE.has_point(p) else PAPER,2)
	notebooks(a,p)
	var same=a.where()==a.last and not (a.tail and a.using_current())
	var lead="接着走" if same else ("再逛逛" if a.tail and a.using_current() and a.idx==a.stand else "去这里")
	var start=81
	var more=a.doors.size()>1
	if a.message>=0:
		var note=a.messages[a.message]
		var sender=a.Route.Words.WORDS[note.id][0]
		envelope(106,683,25.,LIGHT,true)
		ink(sender,151,694,28,LIGHT,0,104)
		if more:ink(a.Corners.NAMES[a.where()],148,657,20,BLUE,0,113)
		start=257
		lead="去找找"
	elif more:
		var title=a.Corners.NAMES[a.where()]
		ink("↑↓",78,693,25,CHALK if a.SIDES.has_point(p) else LIGHT)
		ink(title,131,694,29,LIGHT,0,134)
		strokes([133,701,145,702,132+29.*title.length(),699],Color(LIGHT,.58))
		start=277
	if a.fold>=0:
		lead="接着玩"
		if not more:
			corner(Vector2(88,682),true)
			start=128
	ink(("「"+a.street()+"」") if a.message>=0 else a.street(),start,694,29,CHALK,0,1002-start)
	if not a.corners.is_empty():
		var letters="H   翻个折角" if a.fold<0 else "H   下一角"
		if a.fold>=0 and a.corners.size()==1:letters="H   放平"
		ink(letters,939,757,23,LIGHT if a.CORNER.has_point(p) else PAPER,1,144)
	ink("← →  选地方     1—0  K  T  G  Y  L",80,757,23,PAPER,0,363)
	if a.last!="":ink("R   上回在"+a.Corners.NAMES.get(a.last,a.TITLE[a.stand]),464,757,23,LIGHT if a.AGAIN.has_point(p) else PAPER,0,202)
	if not a.messages.is_empty():
		var accent=a.CALL.has_point(p) or a.message>=0
		var tip="捎句话" if a.message<0 else ("下一句" if a.messages.size()>1 else "放回去")
		envelope(707.,748.,15.,LIGHT if accent else PAPER,accent)
		ink("V   "+tip,735,757,23,LIGHT if accent else PAPER,0,117)
	var notice=a.shadow if a.shadow!="" else ("退格回正篇" if can_return else ("两本分开记" if a.last=="" else ""))
	if not notice.is_empty():ink(notice,1106 if a.last!="" else 847,757,22,BLUE,1,161)
	var bright=a.BUTTON.has_point(p)
	var shift=4.*sin(t*2.916) if not bright else 9.
	var x=1091.
	ink("E",x,690,26,LIGHT,1,0,d.mono)
	u.draw_arc(Vector2(x,680),23.,-.12,TAU-.263,34,Color(LIGHT,.84),1.86,true)
	ink(lead,x+47.,693,37,CHALK if bright else LIGHT)
	strokes([1275+shift,680,1335+shift,679,1315+shift,669,1335+shift,679,1316+shift,690],LIGHT,2.92)
	var close="回正篇" if a.tail and can_return else ("回标题" if a.tail else "收起")
	ink("Esc    "+close,1356,757,23,LIGHT if a.OUT.has_point(p) else BLUE,2)

func draw(ui,a):
	if reader.opened:
		reader.draw(ui)
		return
	u=ui
	d=u.press
	t=a.t
	basis=fit(ui)
	u.draw_rect(Rect2(Vector2.ZERO,u.size),Color("102329eb"))
	u.draw_texture_rect(u.grain,Rect2(Vector2.ZERO,u.size),true,Color("819c950f"))
	var p=basis.affine_inverse()*u.get_local_mouse_position()
	u.draw_set_transform_matrix(basis)
	if not printing:draw_map(a,p,u.can_return)
	else:u.draw_rect(Rect2(-2,-2,1444,814),Color("213738"))
	if a.letters:letter_page(a,p)
	u.draw_set_transform(Vector2.ZERO)
	d=null
	u=null
