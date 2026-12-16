extends RefCounted
# Three seconds are sampled from the game viewport only. Frames remain in the
# local bookmark. The class group, the recipient and the send action are fiction.
const W=320
const H=180
const FRAMES=15
const SUBJECTS={"minnows":"捞上来又放走","shells":"四只脚的帮手","rainbow":"你袖子上的一截","window":"我的镜头","second":"还有这一段","ridge":"从坡上望下去"}
const SOUNDS={"minnows":"splash","shells":"snap","rainbow":"splash","window":"sparrow","second":"huang","ridge":"ringing"}
const AFTER={"minnows":"快拍！哎呀跑了。","shells":"别吃，那是种子！","rainbow":"你往我这儿挪挪。","window":"你拍的是哪儿呀？","second":"这回稳多了。","ridge":"这是回家的车吗？"}
const SIZE_LIMIT=28000
const BAR=Color("1e2529")
var tape=""
var elapsed=.0
var packet=[]
var timer=.0
var shots={}
var slot=0
var playing=false
var position=.0
var mute=false
var list=[]
var stage=""
var old=-1
var tail=.0

static func readable(frame):
	# The encoder below writes simple lossy WebP, VP8 without metadata.
	if not frame is PackedByteArray or frame.size()<30 or frame.size()>SIZE_LIMIT:return false
	if frame.decode_u32(0)!=0x46464952 or frame.decode_u32(8)!=0x50424557 or frame.decode_u32(12)!=0x20385056:return false
	if frame.decode_u32(4)+8!=frame.size() or frame.decode_u32(16)+20>frame.size():return false
	if frame[23]!=0x9d or frame[24]!=1 or frame[25]!=0x2a:return false
	return frame.decode_u16(26)==W and frame.decode_u16(28)==H

static func valid(data):
	var reel=data.get("north_reel",{})
	if not reel is Dictionary or reel.size()>SUBJECTS.size():return false
	for id in reel:
		if not id in SUBJECTS or not reel[id] is Array or reel[id].size()>FRAMES:return false
		for frame in reel[id]:
			if not readable(frame):return false
	for field in ["north_fish","north_pods","north_water","north_custom"]:
		var count=data.get(field,0)
		if not count is int or count<0 or count>63:return false
	for field in ["north_bow","north_duet","north_paws","north_muted","north_alone","north_fare","north_shift","north_shadow","north_secret"]:
		if not data.get(field,false) is bool:return false
	var pick=data.get("north_cut","")
	if pick!="" and not pick in SUBJECTS:return false
	if pick!="" and (not data.has("north_alone") or not data.has("north_muted")):return false
	return true

static func develop(frame):
	if not readable(frame):return null
	var picture=Image.new()
	if picture.load_webp_from_buffer(frame)!=OK or picture.get_size()!=Vector2i(W,H):return null
	return ImageTexture.create_from_image(picture)

func develop_all(g):
	list=[]
	shots.clear()
	var reel=g.read.get("north_reel",{})
	for id in SUBJECTS:
		if not reel.has(id):continue
		var photos=[]
		for frame in reel[id]:
			var tex=develop(frame)
			if tex:photos.append(tex)
		if photos.size()>0 or DisplayServer.get_name()=="headless":
			list.append(id)
			shots[id]=photos

func take(g,key):
	if tape!="":keep(g)
	elapsed=.0
	timer=.132
	tape=key
	packet=[]

func record_frame(g):
	if DisplayServer.get_name()=="headless":return
	# Capturing is synchronous: no outstanding callbacks to outlive a scene.
	var view=g.get_viewport().get_texture()
	if not view:return
	var image=view.get_image()
	if not image or image.is_empty():return
	var size=image.get_size()
	var edge=minf(float(size.x)/W,float(size.y)/H)*.713
	var extent=Vector2i(roundi(W*edge),roundi(H*edge))
	var cut=Rect2i((size-extent)/2,extent)
	var film=image.get_region(cut)
	film.resize(W,H,Image.INTERPOLATE_LANCZOS)
	film.convert(Image.FORMAT_RGB8)
	var bytes=film.save_webp_to_buffer(true,.806)
	if bytes.size()>SIZE_LIMIT:bytes=film.save_webp_to_buffer(true,.534)
	if readable(bytes):packet.append(bytes)

func expose(g,dt):
	if tape=="" or g.ui.paused:return
	elapsed+=dt
	timer-=dt
	if timer<=.0 and packet.size()<FRAMES:
		record_frame(g)
		timer+=3./FRAMES
	if elapsed>=3.:keep(g)

func keep(g):
	if tape=="":return
	if not packet.is_empty() or DisplayServer.get_name()=="headless":
		if not g.read.has("north_reel"):g.read["north_reel"]={}
		g.read.north_reel[tape]=packet
		if tape in ["window","second"]:g.read["north_custom"]=mini(2,g.read.get("north_custom",0)+1)
	packet=[]
	tape=""

func cancel():
	tape=""
	packet=[]

var tape_day=""

func begin(g,play):
	tape_day=preload("res://scripts/chapters/atlas_data.gd").summer(g.read)
	time_reset()
	g.north.sounds.reel=.0
	if play.mode in ["wait","replay"]:
		stage=play.mode
		if stage=="wait":
			g.hold_view(g.north.land.P+Vector3(4.859,9.591,-40.512),g.north.land.P+Vector3(2.972,10.978,-39.592),54.)
		else:
			develop_all(g)
			slot=list.find(g.read.north_cut)
			g.snd.fx("tick",-17.)
		return
	if play.mode=="lens":
		stage="lens"
		g.eye.fov=69.
		return
	stage="pan"
	g.hold_view(g.north.land.P+Vector3(.051,10.151,-40.069),g.north.land.P+Vector3(-3.316,4.321,8.197),59.)
	take(g,"ridge")

func time_reset():
	playing=false
	position=.0
	slot=0
	mute=false
	tail=.0
	old=-1

func edit(g):
	stage="edit"
	g.north.sounds.reel=1.
	develop_all(g)
	if list.is_empty():
		# Unknown renderer or excluded viewport. Keep the scene available as a live cut.
		list=["ridge"]
		shots={"ridge":[]}
	slot=0
	playing=true
	position=.0
	old=-1
	tail=0.
	g.snd.fx("ping",-18.,1.136)

func input(g,play,ev,key,click):
	var hit=click or key in [KEY_ENTER,KEY_SPACE,KEY_E]
	if stage in ["wait","replay"]:
		if hit and position>.38:play.finish(g)
		return
	if stage=="lens":
		if ev is InputEventMouseMotion:
			g.player.rotation.y-=ev.relative.x*.00118*g.sens
			g.eye.rotation.x=clampf(g.eye.rotation.x-ev.relative.y*.00118*g.sens,-1.334,1.334)
		if hit and tape=="":
			g.snd.fx("ping",-23.,1.44)
			take(g,"window" if g.read.get("north_custom",0)==0 else "second")
			stage="take"
		return
	if stage!="edit":return
	var dir=0
	if ev is InputEventMouseButton and ev.pressed:
		if ev.button_index==MOUSE_BUTTON_WHEEL_UP:dir=-1
		if ev.button_index==MOUSE_BUTTON_WHEEL_DOWN:dir=1
	if key in [KEY_A,KEY_LEFT]:dir=-1
	if key in [KEY_D,KEY_RIGHT]:dir=1
	if dir:
		slot=posmod(slot+dir,list.size())
		position=.0
		playing=true
		old=-1
		g.snd.fx("tick",-21.,.717)
	if key in [KEY_W,KEY_S,KEY_UP,KEY_DOWN]:
		mute=not mute
		position=.0
		g.snd.fx("tick",-22.,.868)
	if key==KEY_SPACE:playing=not playing
	if key in [KEY_E,KEY_ENTER] or click:
		g.read["north_cut"]=list[slot]
		g.read["north_muted"]=mute
		g.read["north_alone"]=false
		play.finish(g)

func skip(g,play):
	if stage=="pan":
		if packet.is_empty() and DisplayServer.get_name()!="headless":return
		keep(g)
		edit(g)
		return
	if stage=="edit":
		g.read["north_cut"]=list[slot]
		g.read["north_muted"]=mute
		g.read["north_alone"]=true
	else:cancel()
	play.finish(g)

func step(g,play,dt):
	if stage in ["wait","replay"]:
		position+=dt
		if position>=3.:play.finish(g)
		return
	if stage in ["lens","take"]:
		var motion=play.axis()
		g.player.rotation.y-=dt*motion.x*1.026
		g.eye.rotation.x=clampf(g.eye.rotation.x-dt*motion.y*.758,-1.317,1.317)
		if stage=="take" and tape=="":
			stage="kept"
			play.finish(g)
		return
	if stage=="pan":
		if tape=="":edit(g)
		return
	if stage!="edit":return
	if not playing:return
	position=fmod(position+dt,3.)
	if position<dt or old!=slot:
		old=slot
		tail=.0
		if not mute:g.snd.fx(SOUNDS[list[slot]],-18.,1.043)
	if position>=1.07 and tail<1. and not mute:
		tail=1.
		match list[slot]:
			"shells":g.snd.fx("huang",-16.,.961)
			"minnows","rainbow":g.snd.fx("splash",-21.,.87)
			"ridge":g.snd.fx("ping",-19.,.812)

func words():
	return ""

func leave(g):
	g.north.sounds.reel=.0
	if stage=="kept":
		var kept=g.read.get("north_reel",{})
		if not kept.has("window"):
			return ["陈小满|没转。把带子倒一下再试试？"]
		if not kept.has("second"):return ["陈小满|行，这三秒归你。到坡上找个背光的地方，咱们再挑。"]
		return []
	if stage=="edit":return g.north.good_take(g)
	return []

func draw(u):
	var d=u.press
	var x=u.size.x*.5
	var h=u.size.y
	if stage=="wait":return
	if stage=="replay":
		if slot<0 or shots[list[slot]].is_empty():return
		var saved=shots[list[slot]]
		var at=mini(saved.size()-1,floori(saved.size()*position/3.))
		var saved_size=Vector2(16,9)*minf(x/8.,h/9.)*.734
		var pos=u.size*.5
		var weight=smoothstep(.0,.24,position)*(1.-smoothstep(2.67,3.,position))
		u.draw_rect(Rect2(Vector2.ZERO,u.size),Color(.008,.015,.023,weight*.867))
		u.draw_set_transform(pos,-.021,Vector2.ONE)
		u.draw_texture_rect(saved[at],Rect2(-saved_size*.5,saved_size),false,Color(1.,1.,1.,weight))
		d.print_ink(u,tape_day+"     "+SUBJECTS[list[slot]],Vector2(-saved_size.x*.5,saved_size.y*.5+37),23,Color(d.CHALK,weight),d.hand)
		u.draw_set_transform(Vector2.ZERO)
		return
	if stage=="edit":
		draw_edit(u)
		return
	var aspect=minf(u.size.x/16.,h/9.)*.713
	var size=Vector2(16,9)*aspect
	var rect=Rect2((u.size-size)*.5,size)
	var hi=d.CHALK
	for b in [Rect2(0,0,x*2.,rect.position.y),Rect2(0,rect.end.y,x*2.,rect.position.y+1.),Rect2(0,rect.position.y,rect.position.x,size.y),Rect2(rect.end.x,rect.position.y,rect.position.x+1.,size.y)]:
		u.draw_rect(b,Color(.026,.043,.052,.718))
	for a in [-1,1]:
		for b in [-1,1]:
			var p=rect.get_center()+size*Vector2(a,b)*.5
			u.draw_polyline(PackedVector2Array([p-Vector2(24.*a,0),p,p-Vector2(0,22.*b)]),hi,2.,true)
	var recording=tape!=""
	var color=Color("f37758") if recording else hi
	var elapsed_text="00:0%d    /    00:03"%clampi(int(elapsed),0,3) if recording else "待机     SP"
	u.draw_circle(Vector2(rect.position.x+9.,rect.position.y*.56),7.,color)
	d.print_ink(u,elapsed_text,Vector2(rect.position.x+31.,rect.position.y*.56+8),23,color,d.hand,0,1)
	d.print_ink(u,"2001. 7.26     河湾",Vector2(rect.end.x,rect.position.y*.56+8),22,hi,d.hand,2)
	var label="看一眼来时的路         F  先挑片子" if stage=="pan" else ("录制中       F  取消" if recording else "鼠标或 WASD  取景       空格  录三秒       F  收起")
	d.print_ink(u,label,Vector2(x,rect.end.y+rect.position.y*.56),23,hi,d.hand,1,2,x*1.66)
	if recording:u.draw_line(Vector2(rect.position.x,rect.end.y+4),Vector2(rect.position.x+rect.size.x*clampf(elapsed/3.,.0,1.),rect.end.y+4),color,4.)

func draw_edit(u):
	var d=u.press
	var x=u.size.x*.5
	var h=u.size.y
	var id=list[slot]
	var photos=shots[id]
	var index=mini(photos.size()-1,int(photos.size()*position/3.))
	if index>=0:
		var rect=Rect2(Vector2.ZERO,u.size)
		var width=minf(u.size.x,h*16./9.)
		rect.size=Vector2(width,width*9./16.)
		rect.position=(u.size-rect.size)*.5
		u.draw_rect(Rect2(Vector2.ZERO,u.size),BAR)
		u.draw_texture_rect(photos[index],rect,false)
	var frame=Vector2(x,h*.76)
	var length=minf(832.,u.size.x*.741)
	u.draw_texture_rect(u.grad,Rect2(0,h*.493,u.size.x,h*.51),false)
	u.draw_texture_rect(u.grad,Rect2(0,0,u.size.x,-h*.271),false)
	d.print_ink(u,"校庆带   ·   高三三班",Vector2(x-length*.5,h*.092),23,d.CHALK,d.body,0,4)
	d.print_ink(u,"7月"+tape_day.right(2)+"日     17:08",Vector2(x+length*.5,h*.092),22,d.CHALK,d.hand,2,4)
	var text="「"+AFTER[id]+"」" if not mute else "只留画面"
	if playing and position<.55 and not mute:text="听听原声"
	d.print_ink(u,text,frame+Vector2(0,-92),25,d.CHALK,d.hand,1,4,length)
	d.print_ink(u,"〈   "+SUBJECTS[id]+"   〉",frame+Vector2(0,-42),33,d.CHALK,d.body,1,4)
	var p=frame-Vector2(.5*length,0)
	u.draw_line(p,p+Vector2(length,0),Color(d.CHALK,.68),1.3)
	for j in range(96):
		var amount=j/95.
		var meter=1.5 if mute else (4.+12.*absf(sin(j*1.979+slot)*cos(.41*j))+5.*sin(j*.171))
		var a=p+Vector2(length*amount,0)
		u.draw_line(a-Vector2(0,meter*.57),a+Vector2(0,meter*.59),d.OCHRE if amount<position/3. else Color(d.CHALK,.76),2.7)
	var cursor=p+Vector2(position/3.*length,0)
	u.draw_line(cursor-Vector2(0,14),cursor+Vector2(0,16),d.CHALK,2.3)
	d.print_ink(u,"%02d  /  %02d"%[slot+1,list.size()],p+Vector2(0,44),22,d.CHALK,d.hand,0,2)
	d.print_ink(u,"← →  换镜头     ↑ ↓  原声开关     空格  "+("暂停" if playing else "播放"),frame+Vector2(length*.5,44),21,d.CHALK,d.hand,2,3,length*.832)
	d.print_ink(u,"E  抄进校庆带             F  只留给我们",Vector2(x,h*.931),24,d.OCHRE,d.hand,1,2,length)
