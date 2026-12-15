extends "res://scripts/world/room.gd"
var hallway_light=[]
var landing=preload("res://scripts/chapters/landing.gd").new()
var copies=[]
var flats=preload("res://scripts/world/flats.gd").new()
var parents=[]
var flakes
var lamps=[]
var gate
var hall_end
var tin
var gate_block
var clock_light

func expand():
	for z in [9,17]:
		box(1.4,-.08,z,11.2,.145,8,"8b877b")
		box(1.4,3.65,z,11.2,.2,8,"d7d1bf")
		box(6.83,1.8,z,.3,3.6,8,"b9b59f")
		box(6.66,.66,z,.07,1.32,8,"446352")
		box(0,1.82,z+3.97,8,3.64,.14,"d3cab6")
		box(0,.668,z+3.88,8,1.33,.14,"45746d")
		box(-4,1.8,z,.18,3.6,8,"aeb1a9")
		box(4,.54,z,.18,1.08,8,"48756c")
		box(4,3.1,z,.18,1.1,8,"e4d9ba")
		box(4,1.09,z,.32,.07,8,"aaa694")
		box(4,1.32,z-3.2,.21,2.64,1.6,"6c422d")
		box(4.11,1.78,z-3.2,.02,.8,1.23,"233535")
		oval(4.16,1.,z-2.6,.12,.12,.12,"ac9155")
		ink("高二 · 四班" if z==9 else "高二 · 五班",4.11,2.92,z-3.2,.187,"18171d",PI/2)
		for j in 6:
			box(4,1.8,z-2.36+j*1.25,.11,1.54,.05,"3b4c49")
		for y in [1.16,2.48]:
			box(4,y,z,.12,.06,8,"444e4a")
		for j in 10:
			box(5.4,-.004,z-3.7+.8*j,2.55,.005,.006,"676766")
		hallway_light.append(lamp(5.55,2.89,z,.48,"e2ebd5",5.1))
		box(5.4,3.41,z,.24,.18,1.35,"6e7771")
		var panel=box(5.4,3.31,z,.218,.033,1.28,"f1f8ee",self)
		panel.material_override=light_mat
		landing.bulbs.append(panel)
		var other = preload("res://scripts/actors/father.gd").new()
		add_child(other)
		other.make(self,true)
		other.position=Vector3(-2.78,0,z+.53)
		other.rotation.y=PI
		other.following=false
		copies.append(other)
		other.hide()
	solid(6.82,1.8,13,.31,3.6,16.)
	solid(4,1.8,13,.24,3.6,16.)
	solid(5.4,-.09,13,3,.16,16.)
	solid(5.4,1.8,20.732,3,3.6,.18)
	hall_end=solid(5.4,1.6,5,3,3.2,.16)
	hall_end.disabled=true
	box(5.4,1.8,21,3,3.6,.18,"c1bcaa")
	landing.install(self)
	lamp(5.52,2.89,-2,.62,"d0dded",5.)
	box(6.61,1.92,1,.08,1.11,2.43,"6c533f")
	box(6.55,1.92,1,.04,1.04,2.34,"e0d6bf")
	ink("走 廊 内 请 保 持 安 静",6.516,1.92,1,.155,"7d281a",-PI/2)
	flats.construct(self)
	flats.visitors(self)
	tin=pivot(Vector3(-2.14,.836,.244))
	module("MintTin",Vector3.ZERO,tin)
	ink("薄 荷 糖",0,.046,-.005,.029,"17444b",PI,-PI/2,tin)
	ink("清 凉  ·  留 香",0,.046,.02,.009,"9d4933",PI,-PI/2,tin)
	tin.hide()
	batch()
	gate_group=pivot(Vector3.ZERO)
	var start=get_child_count()
	street()
	batch()
	gather_gate(start)
	gate_group.hide()

var gate_group
var hidden_on_snow=[]
func gather_gate(start):
	for i in range(get_child_count()-1,start-1,-1):
		get_child(i).reparent(gate_group,false)

func switch_gate(on):
	if on:
		hidden_on_snow.clear()
		for child in get_children():
			if child is Node3D and child.visible and child!=fixtures and child!=sun and child!=gate_group:
				hidden_on_snow.append(child)
				child.hide()
		gate_group.show()
	else:
		gate_group.hide()
		for n in hidden_on_snow: n.show()
		hidden_on_snow.clear()

func street():
	var outside=pivot(Vector3(30,0,0))
	for k in ["Snow","Houses","Lodge","Gate","LeanTo","Racks"]: module(k,Vector3.ZERO,outside)
	# Winter shadows and lights are hidden together with the whole block.
	for s in [-1,1]:
		solid(30+s*5,1,0,.43,2.2,16)
		solid(30,1,s*7,10,2.2,.24)
		solid(30+3.902*s,1.3,-6.609,1.678,2.6,1.37)
		var at=Vector3(30+3.303*s,0,-2.981)
		module("CourtyardLight",at,self,Vector3(0,PI if s>0 else 0.,0))
		solid(at.x,1.,at.z,.173,2.2,.173)
		lamps.append(lamp(30+s*2.762,4.96,-2.981,2.46,"ffac57",8.2))
		lamp(30+s*3.965,3.671,-6.31,1.01,"ffc670",4.43)
	solid(27.366,.58,2.49,3.319,1.16,1.98)
	for z in [1.655,3.565]:
		for x in [25.52,29.131]: solid(x,1.12,z,.097,2.291,.097)
	ink("县\n第\n一\n中\n学",33.904,1.866,-6.197,.405,"362a24")
	ink("校园安全须知",26.089,1.957,-6.121,.071,"f4db9d").rotation.z=-.043
	ink("门 卫 室",30.122,2.886,-10.377,.212,"fff1cb").shaded=false
	ink("福",31.48,1.908,-10.28,.221,"f5bc54")
	ink("请  按  班  停  放",27.322,2.056,1.495,.143,"efe4c6",PI)
	for z in [-10.13,-8.1]:lamp(30.17,2.528,z,1.28,"ffc467",4.421)
	lamp(30.278,2.751,1.493,1.413,"ffe9b0",4.621)
	shade(27.21,.01,2.556,5.446,2.887)
	shade(30.31,.012,-10.181,5.67,3.642)
	flakes=CPUParticles3D.new()
	add_child(flakes)
	flakes.position=Vector3(30,5.7,-2)
	flakes.amount=1650
	flakes.lifetime=8
	flakes.preprocess=7
	flakes.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	flakes.emission_box_extents=Vector3(7,.4,10)
	flakes.gravity=Vector3(.055,-.082,0)
	flakes.direction=Vector3(.18,-1.,.12)
	flakes.initial_velocity_min=.59
	flakes.initial_velocity_max=.99
	flakes.scale_amount_min=.004
	flakes.scale_amount_max=.014
	flakes.mesh=QuadMesh.new()
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale=true
	m.albedo_color=Color("e5eaf1")
	flakes.mesh.material=m
	flakes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flakes.emitting=false
	flakes.hide()
