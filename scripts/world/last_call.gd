extends RefCounted
# Two gestures in the story, no separate input mode or new save fields.
var body:Node3D
var display=[]
var finish:ShaderMaterial
var raised=false
var lift=0.
var age=0.
var messages=[]

func thread(lines):
	messages=lines.duplicate()
	return lines

func mark(g,line,x,y,z,h,dye="323527",type=null):
	var text=g.room.ink(line,x*.001,y*.001,z*.001,h*.001,dye,0.,0.,body)
	text.font=g.ui.font if type==null else type
	text.shaded=false
	text.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return text

func build(g):
	body=g.room.load_set("Handset06")
	body.name="LastCall"
	body.hide()
	g.eye.add_child(body)
	finish=ShaderMaterial.new()
	finish.shader=preload("res://shaders/handset.gdshader")
	for part in body.find_children("*","MeshInstance3D",true,false):
		part.material_override=finish
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 12:
		var k=i%3-1
		mark(g,"123456789*0#"[i],13.26*k,-19.51-8.44*floorf(i/3.)-k*k*.55,9.79,3.43,"403b32",g.ui.press.mono)
	for line in 5:
		var d=mark(g,"",.0,37.14-6.5*line,10.39,3.84 if line else 3.31)
		display.append(d)

func lower():
	raised=false

func listen(g):
	if g.phase not in ["bus","lastglass"] or g.west.active:return
	var last=g.phase=="lastglass"
	if last:
		if messages.is_empty():return
		if messages.pop_front()!=g.ui.who+"|"+g.ui.caption:
			messages.clear()
			return
	elif g.ui.who!="王杰":return
	var mine=g.ui.who=="远然"
	if not body:build(g)
	if not mine and (lift<.01 or last):
		g.snd.fx("buzz",-19,.81)
		age=0.
	raised=true
	finish.set_shader_parameter("by_window",1. if last else 0.)
	display[0].text=("已发送" if mine else "王杰")+"    "+("19:53" if last else "19:30")
	# The subtitle and its larger accessibility setting remain the authoritative text.
	var rest=g.ui.caption
	for row in range(1,5):
		var cut=mini(8,rest.length())
		if rest.length()>cut:
			if "，。！？、".contains(rest[cut]):cut-=1
			for n in range(cut-1,3,-1):
				if "，。！？".contains(rest[n]):
					cut=n+1
					break
		display[row].text=rest.left(cut)
		rest=rest.substr(cut)
	assert(rest.is_empty(),"SMS too long for the display")
	body.show()
	pose(g)

func tick(g,dt):
	if not body or not body.visible:return
	age+=dt
	lift=move_toward(lift,1. if raised else 0.,dt*(2.64 if raised else 3.7))
	if lift<=.0 and not raised:
		body.hide()
		return
	pose(g)

func pose(g):
	var ease=smoothstep(0.,1.,lift)
	var breath=sin(age*2.13)*.00067 if g.bob else 0.
	var hum=.00113*sin(age*60.)*maxf(0.,1.-age*2.7) if g.bob else 0.
	var d=.134*tan(deg_to_rad(33.))/tan(deg_to_rad(g.eye.fov*.5))
	body.position=Vector3(-.051-.028*(1.-ease)+hum,-.024+breath-.161*(1.-ease),-d)
	body.rotation=Vector3(.066-.68*(1.-ease),.107+.115*(1.-ease),-.116+breath*5.-.24*(1.-ease))
