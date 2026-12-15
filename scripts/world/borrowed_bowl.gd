extends RefCounted
# A prop that can move between the food station, the exam room and the
# empty school. The base is flush with the supporting wood at rest.
const REST=Vector3(1.274,.367,-2.591)
var node
var scratch
var sticks
var tape
var ground=Vector3.ZERO
var flip=.0
var target=.0
var turn=.0
var face=.0
var time=.0

func put(g,parent,at,chalk=false,taped=false):
	if not is_instance_valid(node):
		node=g.room.load_set("BlueBowl07")
		parent.add_child(node)
		sticks=node.find_child("Stubs",true,false)
		tape=node.find_child("Protector",true,false)
		scratch=g.room.ink("满",0.,.002,0.,.058,"57342b",.0,PI*.5,node)
		scratch.font=g.ui.press.hand
	elif node.get_parent()!=parent:node.reparent(parent,false)
	node.show()
	sticks.visible=chalk
	tape.visible=taped
	ground=at
	time=.0
	flip=.0
	target=.0
	turn=.0
	face=.0
	tick(.0)

func tilt(over):
	target=1. if over else .0

func tick(dt):
	time+=dt
	flip=move_toward(flip,target,dt*2.146)
	turn=move_toward(turn,face,dt*6.1)
	var f=smoothstep(.0,1.,flip)
	node.position=ground+Vector3(-.012,.178,.061)*f+Vector3.UP*(.068*sin(f*PI)+.0022*f*sin(time*2.56))
	node.rotation=Vector3(-2.391*f,turn+.285*f,-.072*f)
