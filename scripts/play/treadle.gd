extends RefCounted
const Work=preload("res://scripts/play/noon_work.gd")
var trace=PackedByteArray()
var offset=.0
var pen=.0
var speed=.0
var angle=.0
var foot=false
var mouse=false
var left=false
var right=false
var seek=.0
var assist=false
var side=1.
var beat=-1
var unpick=false

func release():
	left=false
	right=false
	mouse=false
	foot=false
	speed=.0
	assist=false

func start(room):
	release()
	trace.clear()
	offset=.0
	angle=.0
	pen=.0
	seek=.0
	side=1.
	beat=-1
	unpick=false
	room.drawer.hide()
	room.cloth.show()
	room.thread_line(trace)
	room.motor(.0,.0)

func finished():
	return trace.size()==Work.POINTS

func result():
	return Work.pocket({"noon_stitch":trace}) if finished() else ""

func feed(g,room,dt):
	if unpick:
		offset=maxf(.0,offset-1.026*dt)
		angle-=38.*dt
		trace.resize(mini(trace.size(),ceili(offset*(Work.POINTS-1))))
		if not trace.is_empty():pen=(int(trace[-1])-100.)/100.
		else:start(room)
	elif not finished():
		var spin=assist or mouse or foot
		speed=move_toward(speed,1. if spin else .0,dt*(1.83 if spin else 4.105))
		if right!=left:
			seek=clampf(seek+(1. if right else -1.)*dt*1.827,-1.,1.)
			side=1. if right else -1.
		if assist:seek=side*Work.width_at(offset*(Work.POINTS-1))/100.
		pen=move_toward(pen,seek,dt*2.363)
		offset=minf(1.,offset+speed*dt*.114)
		if speed>.0:
			for i in range(trace.size(),floori(offset*(Work.POINTS-1))+1):
				trace.append(roundi((pen+1.)*Work.CENTER))
			angle=offset*(Work.POINTS-1)*TAU*2.
			if floori(angle/TAU)!=beat:
				beat=floori(angle/TAU)
				g.snd.fx("bobbin",-23.4,.902+.162*speed+.023*sin(beat*1.757))
		if finished():
			release()
			g.snd.fx("chair",-25.,1.393)
	room.motor(angle,speed)
	room.thread_line(trace,pen,offset)

func input(g,room,ev,k,click):
	if k==KEY_Z:
		if not trace.is_empty():
			release()
			unpick=true
			g.snd.fx("slide",-19.,1.027)
		else:start(room)
		return
	if finished() or unpick:return
	if k==KEY_F:
		assist=not assist
		if not assist:release()
		return
	if ev is InputEventKey:
		var held=ev.pressed and not ev.echo
		match ev.keycode:
			KEY_A,KEY_LEFT:
				left=held
				if held:
					seek=maxf(-1.,seek-.139)
					side=-1.
			KEY_D,KEY_RIGHT:
				right=held
				if held:
					seek=minf(1.,seek+.139)
					side=1.
			KEY_SPACE:
				foot=held
				if held:assist=false
	if ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_LEFT:
		mouse=click
		if mouse:assist=false
	if ev is InputEventMouseMotion and mouse:
		seek=clampf(seek+ev.relative.x*.0067,-1.,1.)
		if abs(seek)>.1:side=signf(seek)
