extends RefCounted
# One Blender object set. The pupil turns it over on the playground, and
# cues the same spindles and keys in the personal transcript.
var keys=[]
var spools=[]
var needle
var label
var side
var title
var machine
var pos=0.
var power

func build(g,parent,leads=true):
	var w=g.room
	machine=w.load_set("Homeroom06")
	parent.add_child(machine)
	for i in 4:keys.append(machine.find_child("Key"+str(i),true,false))
	for i in 2:spools.append(machine.find_child("Wheel"+str(i),true,false))
	needle=machine.find_child("Tune",true,false)
	machine.find_child("Buds",true,false).visible=leads
	side=w.ink("A",-.0486,.02438,-.016237,.00862,"fff0be",0,-PI*.5,machine)
	side.font=g.ui.press.sign
	side.shaded=false
	label=w.ink("家 长 会",-.0106,.02427,-.0163,.00784,"183f47",0,-PI*.5,machine)
	label.font=g.ui.press.hand
	label.shaded=false
	title=w.ink("高 二   ⑶",.021113,.0243,-.0159,.00433,"624930",0,-PI*.5,machine)
	title.font=g.ui.press.hand
	title.shaded=false
	var words=w.ink("FM  76   80   84",-.0461,.020887,-.0365,.00365,"ffe1a2",0,-PI*.5,machine)
	words.font=g.ui.press.mono
	words.shaded=false
	var counter=w.ink("C – 60  /  NORMAL",-.0084,.02393,.02513,.00331,"524634",0,-PI*.5,machine)
	counter.font=g.ui.press.mono
	var sign=w.ink("声   远",.05899,.02082,-.0286,.00461,"e2d7ac",0,-PI*.5,machine)
	sign.font=g.ui.press.header
	power=w.lamp(.065,.033,-.039,.716,"ff3b18",.034,machine)
	return machine

func turn(amount):
	pos+=amount
	spools[0].rotation.y=pos
	spools[1].rotation.y=pos*.79

func seek(t):
	needle.position.x=lerpf(-.058,.048,t)
