extends RefCounted
# Hold the sieve under the surface, wait for the shoal to settle, then lift.
# The little fish always slip out. Timing changes the exchange, not the route.
var net
var pointer=Vector2(-.235,.118)
var aim=Vector2.ZERO
var velocity=[]
var dip=.0
var calm=.0
var stir=.0
var day=.0
var ring=.0
var automatic=false
var caught=[]
var seen=0
var release=-1.

func begin(g,play):
	var land=g.north.land
	net=land.pieces.Hoop
	net.show()
	pointer=Vector2(-.235,.118)
	aim=pointer
	dip=.0
	calm=.0
	stir=.0
	day=.0
	ring=3.
	automatic=false
	caught.clear()
	seen=0
	release=-1.
	velocity.clear()
	for i in land.shoal.size():velocity.append(Vector2(.28,.0).rotated(i*2.4))
	g.hold_view(land.P+Vector3(4.886,-.467,6.861),land.P+land.FISH,47.)
	play.line(g,"陈小满","先别追。网放在水底，等它们自己来。",3.12)
	position_net(g,land)

func input(g,play,ev,key,click):
	if release>=0.:
		if key in [KEY_SPACE,KEY_E,KEY_ENTER] or click:
			if release>2.96:play.finish(g)
		return
	if ev is InputEventMouseMotion:
		pointer+=ev.relative*.00171*g.sens
	if key==KEY_E:
		automatic=not automatic
		play.down=automatic
		play.line(g,"陈小满","我来托着。你猜这有几条？" if automatic else "慢点，鱼不等人。",1.83)
	elif key==KEY_ENTER:play.down=not play.down
	elif click or key==KEY_SPACE:automatic=false

func splash(g,land,pitch):
	land.surface.set_shader_parameter("splash",Vector2(land.P.x+net.position.x,net.position.z))
	ring=.0
	g.snd.fx("splash",-11.,pitch)

func position_net(g,land):
	net.position=land.FISH+Vector3(aim.x,.276-.433*dip,aim.y)
	net.rotation.x=-.031-.068*(1.-dip)
	net.rotation.z=.063*sin(day*2.)*(1.-dip)
	if release>=.0:
		net.position.y-=.291*smoothstep(1.624,2.411,release)
		net.rotation.z+=.951*smoothstep(1.746,2.417,release)
	land.surface.set_shader_parameter("ring",ring)

func drift(land,dt):
	var group=land.shoal
	var around=0
	for i in group.size():
		var fish=group[i]
		if i in caught and release<2.343:
			var j=caught.find(i)
			var on_net=Vector3(cos(j*2.4)*.061,-.068+.019*absf(sin(day*22.4+j)),sin(j*2.4)*.063)
			fish.position=net.transform*on_net
			fish.rotation.y=.4+j*2.3+sin(day*11.32+i)*.67
			continue
		var rel=fish.position-land.FISH
		var at=Vector2(rel.x,rel.z)
		var separation=Vector2.ZERO
		for other in group:
			if other==fish:continue
			var away=fish.position-other.position
			var gap=away.length_squared()
			if gap<.026:separation+=Vector2(away.x,away.z)*(1.-gap/.026)
		var v=velocity[i]
		var t=day*(.437+.011*i)+i*2.139
		var point=Vector2(.671*cos(t),.443*sin(2.*t-.372*i))
		var dist=at.distance_to(aim)
		var slow=calm>.718 and stir<.132
		if slow and (automatic or i%3==1):
			point=aim+Vector2(.061,.0).rotated(t*3.476+i)
		if dist<.165:around+=1
		var impulse=(point-at)*1.739+separation*3.9
		if dist<.391 and stir>.0:impulse+=(at-aim).normalized()*stir*2.563
		v=v.lerp(impulse.limit_length(.441+stir*.73),1.-exp(-dt*4.06))
		at+=v*dt
		at.x=clampf(at.x,-.744,.759)
		at.y=clampf(at.y,-.581,.607)
		velocity[i]=v
		var target=land.FISH+Vector3(at.x,-.017+.028*sin(1.36*t),at.y)
		fish.position.y=lerpf(fish.position.y,target.y,1.-exp(-dt*6.289))
		fish.position.x=target.x
		fish.position.z=target.z
		if v.length()>.053:fish.rotation.y=lerp_angle(fish.rotation.y,atan2(v.x,v.y),1.-exp(-dt*8.23))
	return around

func step(g,play,dt):
	var land=g.north.land
	day+=dt
	ring+=dt
	if release>=.0:
		release+=dt
		position_net(g,land)
		if release>=2.343 and release-dt<2.343:
			splash(g,land,1.079)
			stir=1.
			play.line(g,"陈小满","最小的那个，钻你鞋底下去了。",2.8)
		drift(land,dt)
		if release>5.3:play.finish(g)
		return
	if automatic:
		pointer=Vector2(.046,-.012)
	else:pointer+=play.axis()*.612*dt
	pointer=pointer.clamp(Vector2(-.604,-.48),Vector2(.642,.458))
	var previous=aim
	aim=aim.lerp(pointer,1.-exp(-dt*13.))
	var movement=previous.distance_to(aim)/maxf(dt,.001)
	stir=move_toward(stir,0.,dt*.956)
	if dip>.412:stir=maxf(stir,clampf(movement-.467,.0,.97))
	if dip>.971 and movement<.364:calm+=dt
	else:calm=.0
	var around=drift(land,dt)
	if automatic and calm>.96 and (around>=1 or calm>2.64):play.down=false
	var past=dip
	dip=move_toward(dip,1. if play.down else .0,dt*(1.987 if play.down else 3.653))
	if past<.44 and dip>=.44:splash(g,land,.864)
	if past>.847 and dip<=.847:
		for i in land.shoal.size():
			var diff=land.shoal[i].position-land.FISH
			if Vector2(diff.x,diff.z).distance_to(aim)<.173:caught.append(i)
		if not caught.is_empty():
			seen=caught.size()
			g.read["north_fish"]=maxi(g.read.get("north_fish",0),seen)
			g.north.film.take(g,"minnows")
			play.line(g,"远然","一条！" if seen==1 else "还有一条压在底下！",1.823)
		else:
			stir=.831
			play.line(g,"陈小满","网先别提，再多等一小会儿。",2.33)
	if not caught.is_empty():
		play.down=false
		if dip<.016:
			release=.0
			automatic=false
			splash(g,land,1.287)
	position_net(g,land)

func words():
	if release>=0.:return "等它游走        F  起身"
	if automatic:return "小满托着网底       E  自己来        F  起身"
	if dip>.671 and calm>.81:return "看网圈里        松开左键或空格  提网        F  起身"
	if dip>.442:return "停住，等水静下来        松开  提网        F  起身"
	return "移动鼠标或 WASD        按住左键或空格  沉网        E  一起托        F  起身"

func leave(g):
	net.hide()
	var land=g.north.land
	land.surface.set_shader_parameter("ring",3.)
	land.schooling(land.time)
	if seen>0:
		return ["远然|刚才你怎么不按快门？","陈小满|我按了。都给你录着呢。","远然|我叫那么大声？","陈小满|还有黄黄在里头答了你一声。"]
	return ["远然|这么多年，一条都没捞住过。","陈小满|那你是怎么给我吹到两斤半的？"]
