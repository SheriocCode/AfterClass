extends RefCounted
# One small roll shared between the sitting room, the darkroom and the notebook.
# The pose is expressed in millimetres to avoid different save data at 30/60 fps.
const Site=preload("res://scripts/world/xiangyang.gd")
const PLATE=Vector2i(240,300)
const MAXIMUM=3
const START=[false,0,0,0,true,true,0,0]
const LIMIT=[0,82,59,100,0,0,35,47]
const CUT=.79
const HOLD=[KEY_A,KEY_D,KEY_W,KEY_S,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_Q,KEY_E]
var keys={}
var pose=[]
var last=[]
var exposing=.0
var waiting=false
var teaching=false
var spare=false
var bounce=.0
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
	if r.has("photo_spoken") and (not r.photo_spoken is bool or not r.photo_spoken or items.size()!=MAXIMUM):return false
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
	teaching=false
	spare=album.size()==MAXIMUM and not g.read.has("photo_given")
	bounce=.0
	cancel_press()
	time=.0
	waiting=false
	taking=false
	exposing=.0
	g.ui.game=self
	frame(g)
	if album.size()==MAXIMUM:
		say("王杰    来。换你俩。还站刚才那儿。" if spare else "王杰    这卷儿完啦。挂历后头挑一张？")
		return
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
	var shutter=k in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER] or click
	if album.size()==MAXIMUM:
		# Leave all three exposures and the saved pose alone.
		if spare and shutter:
			pose_back(g,last)
			g.play_lines("photo_fourth")
		elif k==KEY_X:
			pose_back(g,last)
			g.advance()
		return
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
	if k==KEY_H:
		teaching=not teaching
		g.snd.fx("paper",-22.,1.19)
		return
	if k==KEY_X:
		done(g)
		return
	if shutter:
		if previous!=null:
			say("王杰    这张有了。转点儿脸，再来一张？")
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
	if ax(KEY_E,KEY_Q)!=0:bounce=1.63
	tweak(3,roundi(ax(KEY_E,KEY_Q)*scale*3.))
	tweak(6,roundi(ax(KEY_S,KEY_W)*scale))
	frame(g)

func step(g,dt):
	time+=dt
	change=maxf(.0,change-dt)
	bounce=maxf(.0,bounce-dt)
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
	else:g.timeline=["陈小满|这回咱俩挨一块儿了。" if pose[0] else "陈小满|这回给它拍的是单人照。"]
	done(g)

func done(g):
	waiting=false
	taking=false
	cancel_press()
	g.read["photo_pose"]=pose.duplicate()
	g.read["photo_at"]=1
	pose_back(g,last)
	g.advance()

func costume():
	var bloom=pose[0] and pose[4]==pose[5]
	if bloom:return "摘了花" if pose[5] else "戴上花"
	return "松松领子" if pose[4] else "系好领子"

func cue(u,txt,at,width,alignment=0,active=false):
	var d=u.press
	var px=(27 if active else 23) if u.large else (24 if active else 21)
	d.print_ink(u,txt,at,px,d.WHEAT if active else d.PENCIL,d.hand,alignment,1,width)

# Wang Jie has marked off three frames on the end of the roll. Leave the
# pictures in the dark until someone goes behind the curtain to develop them.
func tally(u,at,room):
	var d=u.press
	var used=album.size()
	var text=["还能拍三张","还剩两张","最后一张","这卷拍完了"][used]
	var x=at.x
	if room>222.:
		for j in MAXIMUM:
			var p=Vector2(x,at.y-8.+sin(4.*j))
			u.draw_arc(p,7.,.14+j,6.61+j,19,Color(d.PENCIL,.67),1.45,true)
			if j<used:
				d.rule(u,p+Vector2(-7,8),p+Vector2(8,-10),d.WHEAT,2.2)
			x+=23.
		x+=9.
	cue(u,text,Vector2(x,at.y),room-(x-at.x))

func tips(u,rect,s):
	var left=rect.position.x
	var mid=rect.get_center().y
	var pad=minf(60.*s,left*.17)
	var room=left-pad*2.
	var r=rect.end.x+pad
	var l=left-pad
	var first=mid-32.*s
	if album.size()==MAXIMUM:return
	cue(u,"F    "+("只拍一个" if pose[0] else "俩人挤一挤"),Vector2(r,first),room,0,true)
	if not pose[0] and room>146.:
		var arrow=Vector2(r,first+18.*s)
		var d=u.press
		var stroke=Color(d.WHEAT,.82)
		u.draw_polyline(PackedVector2Array([arrow+Vector2(108,-8),arrow+Vector2(83,2),arrow+Vector2(33,5),arrow-Vector2(20,2)]),stroke,1.76,true)
		d.rule(u,arrow-Vector2(8,8),arrow-Vector2(20,2),stroke,1.9)
		d.rule(u,arrow-Vector2(11,-7),arrow-Vector2(20,2),stroke,1.76)
	if teaching:
		cue(u,"Tab    "+costume(),Vector2(r,first+63.*s),room)
		cue(u,"R    重新摆",Vector2(r,first+115.*s),room)
		cue(u,"鼠标或方向键    挪一挪",Vector2(l,first-64.*s),room,2)
		cue(u,"A D    转脸",Vector2(l,first-12.*s),room,2,keys.has(KEY_A) or keys.has(KEY_D))
		cue(u,"滚轮或 W S    远近",Vector2(l,first+40.*s),room,2,keys.has(KEY_W) or keys.has(KEY_S))
	if teaching or bounce>.0:
		var p=Vector2(l,first+92.*s)
		cue(u,"Q E    拿脸盆反光",p,room,2,bounce>.0)
		if bounce>.0 or pose[3]!=0:
			var level=pose[3]
			var reflect="正对着" if level==0 else (("压暗" if level<0 else "补亮")+"  "+str(absi(level)))
			cue(u,reflect,p+Vector2(0.,37.*s),room,2)

func draw(u):
	if waiting:return
	var d=u.press
	var width=u.size.x
	var height=u.size.y
	var s=minf(width/1296.,height/750.)
	var size=Vector2(.8,1.)*height*CUT
	size*=minf(1.,width*.89/size.x)
	var at=(u.size-size)*.5
	var end=at+size
	var rect=Rect2(at,size)
	d.surround(u,rect,.823)
	for x in [1.,-1.]:
		for y in [1.,-1.]:
			var c=Vector2(at.x if x>0. else end.x,at.y if y>0. else end.y)
			u.draw_polyline(PackedVector2Array([c+Vector2(22.*s*x,.0),c,c+Vector2(.0,22.*s*y)]),Color(d.MILK,.843),1.95*s,true)
	var center=u.size*.5
	var margin=minf(48.*s,at.x*.14)
	var room=maxf(at.x-margin*2.,width*.182)
	var head=at.y*.5+8.
	var feet=height-at.y*.5+8.
	tally(u,Vector2(margin,head),room)
	tips(u,rect,s)
	var out="这张拍过了，换个样儿" if previous!=null else "空格    按快门"
	if album.size()==MAXIMUM:out="空格    换我俩试试" if spare else "X    放下相机"
	else:cue(u,"H    "+("收起提示" if teaching else "摆姿势、调光"),Vector2(margin,feet),room,0,teaching)
	if spare or album.size()<MAXIMUM:cue(u,"X    放下",Vector2(width-margin,feet),room,2)
	d.print_ink(u,out,Vector2(center.x,feet),29 if u.large else 26,d.MILK,d.hand,1,2,width*.405)
	if change>.0:d.print_ink(u,saying,Vector2(center.x,head),26 if u.large else 23,Color(d.MILK,minf(1.,change*2.7)),d.hand,1,2,width*.482)
