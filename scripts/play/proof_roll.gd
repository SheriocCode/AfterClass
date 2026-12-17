extends RefCounted
# One small roll shared between the sitting room, the darkroom and the notebook.
# The pose is expressed in millimetres to avoid different save data at 30/60 fps.
const Site=preload("res://scripts/world/xiangyang.gd")
const PLATE=Vector2i(240,300)
const MAXIMUM=3
const START=[false,0,0,0,true,true,0,0]
const LIMIT=[0,82,59,100,0,0,35,47]
const PAPER=Color("eee6cd")
const PENCIL=Color("b1caca")
const AMBER=Color("e9b475")
const CUT=.79
const HOLD=[KEY_A,KEY_D,KEY_W,KEY_S,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_Q,KEY_E]
var keys={}
var pose=[]
var last=[]
var exposing=.0
var waiting=false
var taking=false
var change=.0
var saying=""
var time=.0
var album=[]
var previous
var residue=.0

static func valid_pose(p):
	if not p is Array or p.size()!=START.size():return false
	for i in range(START.size()):
		if LIMIT[i]==0:
			if not p[i] is bool:return false
		elif not p[i] is int or p[i]< -LIMIT[i] or p[i]>LIMIT[i]:return false
	return true

static func valid(r):
	if not valid_pose(r.get("photo_pose",START)):return false
	if not r.get("photo_at",0) is int or r.get("photo_at",0) not in [0,1,2]:return false
	var items=r.get("photo_roll",[])
	if not items is Array or items.size()>MAXIMUM:return false
	var poses=[]
	for item in items:
		if not item is Dictionary or item.size()!=4 or not valid_pose(item.get("pose")) or item.pose in poses:return false
		if not item.get("rgb") is PackedByteArray or item.rgb.size() not in [0,PLATE.x*PLATE.y*3]:return false
		if not item.get("soak") is Vector2 or not item.soak.is_finite() or item.soak!=item.soak.clamp(Vector2.ZERO,Vector2.ONE):return false
		if not item.get("dry") is bool or item.dry and item.soak!=Vector2.ONE:return false
		poses.append(item.pose)
	for key in ["photo_pick","photo_keep","photo_given"]:
		if not r.has(key):continue
		if not r[key] is int or r[key]<0 or r[key]>=items.size():return false
		if key!="photo_pick" and not items[r[key]].dry:return false
	if r.has("photo_for")!=r.has("photo_given"):return false
	if r.has("photo_for") and (r.photo_for not in ["door","glass"] or not r.has("photo_keep")):return false
	if items.is_empty():return not r.has("photo_pick")
	return r.has("photo_pick") and r.has("photo_keep")==items.any(func(item):return item.dry)

static func image(item,gray=false):
	if item.rgb.is_empty():return null
	var im=Image.create_from_data(PLATE.x,PLATE.y,false,Image.FORMAT_RGB8,item.rgb)
	if gray:im.convert(Image.FORMAT_L8)
	return im

static func texture(item,gray=false):
	var im=image(item,gray)
	if im==null:return null
	return ImageTexture.create_from_image(im)

static func sit(g,p):
	var together=p[0]
	var spacing=.158 if together else .389
	g.studio.land.position_sitters((-.080 if together else .0)+p[1]*.001,p[2]*PI/180.,spacing,p[4],p[5],p[3]*.01)

static func show(g,cam,target,fov):
	g.hold_view(Site.P+cam-Vector3.UP*1.58,Site.P+target,fov)
	g.ui.hint_time=.0
	g.ui.date_time=.0
	g.ui.dot=false
	g.ui.action=""
	g.girl.hide()
	if not g.testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

static func pose_back(g,saved):
	g.player.transform=saved[0]
	g.eye.transform=saved[1]
	g.eye.fov=saved[2]
	g.girl.visible=saved[3]
	g.ui.dot=saved[4]
	g.focusing=false
	g.ui.game=null
	saved.clear()

func begin(g):
	last=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible,g.ui.dot]
	album=g.read.get("photo_roll",[])
	pose=g.read.get("photo_pose",START).duplicate()
	change=.0
	cancel_press()
	time=.0
	waiting=false
	taking=false
	exposing=.0
	g.ui.game=self
	frame(g)
	say("小满    叫它往旁边让让，后头还有一位呢。" if not pose[0] else "小满    挤一挤。左边给我多留点儿。")

func frame(g):
	sit(g,pose)
	var target=Vector3(-1.048,1.028+pose[7]*.001,-2.854)
	show(g,Vector3(-1.048,1.124,-1.677),target,(26.7 if pose[0] else 18.66)+pose[6]*.1)
	previous=null
	for shot in album:
		if shot.pose==pose:previous=shot

func say(line):
	saying=line
	change=3.23

func cancel_press():
	keys.clear()
	residue=.0

func tweak(index,dx):
	pose[index]=clampi(pose[index]+dx,-LIMIT[index],LIMIT[index])

func input(g,e,k,click):
	if waiting:return
	if e is InputEventKey and e.keycode in HOLD:
		if not e.pressed:keys.erase(e.keycode)
		elif not e.echo:
			keys[e.keycode]=true
			shift(g,1.)
		return
	if e is InputEventMouseMotion:
		var delta=e.relative
		if delta.length_squared()>=1.:
			tweak(1,roundi(delta.x*.422))
			tweak(7,roundi(delta.y*.315))
			frame(g)
		return
	if k==KEY_X:
		done(g)
		return
	if k==KEY_SPACE or k in [KEY_ENTER,KEY_KP_ENTER] or click:
		if previous!=null:
			say("王杰    这张有了。转点儿脸，再来一张？")
		elif album.size()==MAXIMUM:
			say("王杰    这卷到头了。去暗房挑一张？")
		else:
			g.snd.fx("flick",-11.,1.32)
			cancel_press()
			waiting=true
			exposing=.0
		return
	if k==KEY_F:
		pose[0]=not pose[0]
		pose[1]=0
		say("小满    葵花戴头上，我坐这边。" if pose[0] else "远然    坐着别动。就你一个。")
	elif k==KEY_TAB:
		var i=4+int(pose[0] and pose[4]==pose[5])
		pose[i]=not pose[i]
		say(("小满    领子给你折好了。" if pose[i] else "远然    有点勒。") if i==4 else ("小满    别碰。就剩这一朵了。" if pose[i] else "小满    我把花儿摘了。"))
	elif k==KEY_R:
		pose=START.duplicate()
		say("王杰    脚底下的白线，中间站好。")
	elif k==KEY_Z or k==KEY_C or (e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]):
		tweak(6,-5 if k==KEY_Z or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_WHEEL_UP) else 5)
	else:return
	g.snd.fx("paper",-19.,1.13)
	frame(g)

func ax(high,low):
	return int(keys.has(high))-int(keys.has(low))

func shift(g,scale):
	tweak(1,roundi(ax(KEY_RIGHT,KEY_LEFT)*scale*2.))
	tweak(7,roundi(ax(KEY_UP,KEY_DOWN)*scale*1.3))
	tweak(2,roundi(ax(KEY_D,KEY_A)*scale*1.8))
	tweak(3,roundi(ax(KEY_E,KEY_Q)*scale*3.))
	tweak(6,roundi(ax(KEY_S,KEY_W)*scale))
	frame(g)

func step(g,dt):
	time+=dt
	change=maxf(.0,change-dt)
	if waiting:
		exposing+=dt
		if exposing>.139 and not taking:
			taking=true
			capture(g)
	elif not keys.is_empty():
		residue+=minf(dt,.1)*60.
		if residue>=1.:
			shift(g,floorf(residue))
			residue-=floorf(residue)

func capture(g):
	var data=PackedByteArray()
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		if not is_instance_valid(g) or not g.is_inside_tree() or g.ui.game!=self:return
		if g.ui.paused or g.ui.pass_card.tuner.active or g.get_tree().paused:
			taking=false
			return
		var im=g.get_viewport().get_texture().get_image()
		if im==null or im.is_empty():
			waiting=false
			taking=false
			say("王杰    快门没走，再按一回。")
			return
		var size=im.get_size()
		var side=mini(floori(size.y*CUT/5.),floori(size.x/4.))
		var rect=Vector2i(4,5)*side
		var cut=im.get_region(Rect2i((size-rect)/2,rect))
		cut.resize(PLATE.x,PLATE.y,Image.INTERPOLATE_LANCZOS)
		cut.convert(Image.FORMAT_RGB8)
		data=cut.get_data()
	album.append({"pose":pose.duplicate(),"rgb":data,"soak":Vector2.ZERO,"dry":false})
	g.read["photo_roll"]=album
	g.read["photo_pick"]=album.size()-1
	g.snd.fx("key",-18.,1.56)
	if album.size()==1:
		g.timeline=["王杰|等会儿，我先把卷儿冲出来。","陈小满|哎，帘子放下！你到底让谁等？","王杰|你俩从日历那头绕进来。红灯底下的盘儿，看见没？"]
	elif album.size()==MAXIMUM:g.timeline=["王杰|没了。底下两张我爸留着拍全家福。","陈小满|那咱去暗房，都洗出来。"]
	else:g.timeline=["陈小满|这回%s。"%("咱俩挨一块儿了" if pose[0] else "给它拍的是单人照")]
	done(g)

func done(g):
	waiting=false
	taking=false
	cancel_press()
	g.read["photo_pose"]=pose.duplicate()
	g.read["photo_at"]=1
	pose_back(g,last)
	g.advance()

func draw(u):
	if waiting:return
	var width=u.size.x
	var height=u.size.y
	var s=minf(width/1296.,height/750.)
	var size=Vector2(.8,1.)*height*CUT
	size*=minf(1.,width*.89/size.x)
	var at=(u.size-size)*.5
	var end=at+size
	for box in [Rect2(.0,.0,at.x,height),Rect2(end.x,.0,at.x,height),Rect2(at.x,.0,size.x,at.y),Rect2(at.x,end.y,size.x,at.y)]:u.draw_rect(box,Color(.029,.056,.069,.763))
	for x in [1.,-1.]:
		for y in [1.,-1.]:
			var c=Vector2(at.x if x>0. else end.x,at.y if y>0. else end.y)
			u.draw_polyline(PackedVector2Array([c+Vector2(22.*s*x,.0),c,c+Vector2(.0,22.*s*y)]),Color(PAPER,.843),1.95*s,true)
	var center=u.size*.5
	u.draw_arc(center,13.*s,.0,TAU,42,Color(PAPER,.247),1.43*s,true)
	var font=u.press.hand
	var n=25 if u.large else 22
	var sub=22 if u.large else 19
	u.press.print_ink(u,"向阳    /    试光",Vector2(43.*s,49.*s),n,PAPER,font,0,2,width*.325)
	u.press.print_ink(u,"全卷三张     已拍"+["〇","一","二","三"][album.size()]+"张",Vector2(width-43.*s,49.*s),sub,AMBER,font,2,2,width*.387)
	var amount=absi(pose[3])
	var light="脸盆    "+("压暗" if pose[3]<0 else "补亮")+"  "+str(amount)
	var out="有这一张了" if previous!=null else "空格    按快门"
	if album.size()==MAXIMUM:out="拍完了    X  去暗房"
	u.press.print_ink(u,out,Vector2(center.x,end.y+43.*s),n,PAPER,font,1,2,width*.487)
	u.press.print_ink(u,"X    放下",Vector2(width-43.*s,height-35.*s),sub,PENCIL,font,2,2,width*.201)
	u.press.print_ink(u,light,Vector2(43.*s,height-35.*s),sub,PENCIL,font,0,2,width*.278)
	var left=["方向键    挪一挪","A  D    转脸","Q  E    反光","W  S    远近"]
	var right=["F    "+("一个人" if pose[0] else "俩人合照"),"Tab    整理衣裳","R    重摆"]
	for i in range(4):
		var y=height*(.397+i*.067)
		u.press.print_ink(u,left[i],Vector2(at.x-.058*width,y),sub,PENCIL,font,2,2,at.x-.073*width)
		if i<3:u.press.print_ink(u,right[i],Vector2(end.x+.058*width,y),sub,AMBER if i==0 else PENCIL,font,0,2,at.x-.073*width)
	if change>.0:u.press.print_ink(u,saying,Vector2(center.x,at.y-23.*s),sub,Color(PAPER,minf(1.,change*2.7)),font,1,3,width*.434)
