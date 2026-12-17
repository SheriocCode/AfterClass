extends Node3D
# A small piece of writing on a real object. Only redraw while the pen moves.
const Pen=preload("res://scripts/world/pen_marks.gd")
var stage=0
var stroke=0.
var paper
var grain
var viewport
var canvas
var speed=0.
var up=0.
var close=0.
var still=false
var player
var facing=0.

func install(g,art=null):
	process_mode=Node.PROCESS_MODE_PAUSABLE
	name="SignedDrawing" if art else "Signature"
	paper=art
	if art:
		player=g.player
		facing=player.rotation.y
	grain=g.ui.grain
	hide()
	set_process(false)
	if DisplayServer.get_name()=="headless":return
	var dims=Vector2i(1536,1084) if paper else Vector2i(1500,750)
	viewport=SubViewport.new()
	add_child(viewport)
	viewport.size=dims
	viewport.transparent_bg=not paper
	viewport.disable_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	canvas=Control.new()
	viewport.add_child(canvas)
	canvas.size=Vector2(dims)
	canvas.draw.connect(draw_page)
	var mesh=MeshInstance3D.new()
	add_child(mesh)
	mesh.mesh=QuadMesh.new()
	mesh.mesh.size=Vector2(.416,.2936) if paper else Vector2(.30,.15)
	mesh.position.z=0. if paper else .0036
	mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	if not paper:
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.render_priority=4
	mat.albedo_texture=viewport.get_texture()
	mesh.material_override=mat
	if paper:
		var grip=g.room.module("Grip",Vector3(.193,-.135,.001),self)
		grip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func write(g,next):
	stage=next
	still=not g.bob
	var start=(next>0 if paper else next==3)
	stroke=0. if start and not still else 1.
	speed=1.56 if paper else 1.21
	if paper and next==0:
		up=1. if still else .0
		close=.0
		hold()
	show()
	refresh()
	set_process(stroke<1. or (paper and (up<1. or (close>0. and close<1.))))

func look(g):
	still=not g.bob
	close=1. if still else .001
	hold()
	set_process(not still or stroke<1.)

func put_away():
	set_process(false)
	hide()

func hold():
	var t=smoothstep(0.,1.,close)
	var aspect=get_viewport().get_visible_rect().size.aspect()
	var x=clampf(.208-.034*aspect,.138,.158)
	# Keep Xiaoman in the other half of the frame as the page comes up.
	player.rotation.y=facing+.284*smoothstep(0.,1.,up)
	# Bring the bottom right, not the centre of the paper, up to eye level.
	position=Vector3(-x-.025*t,.021+.064*t-.302*(1.-smoothstep(.0,1.,up)),-.547+.232*t)
	rotation=Vector3(-.149+.073*t,-.22+.15*t,.058-.041*t)

func _process(dt):
	if paper:
		up=minf(1.,up+dt*3.23)
		if close>0.:close=minf(1.,close+dt*2.31)
		hold()
	if stroke<1.:
		stroke=minf(1.,stroke+dt*speed)
		refresh()
	if stroke>=1. and (not paper or (up>=1. and (close==0. or close==1.))):
		set_process(false)

func refresh():
	if viewport:
		canvas.queue_redraw()
		viewport.render_target_update_mode=SubViewport.UPDATE_ONCE

func draw_page():
	if not paper:
		Pen.report(canvas,stage,stroke)
		return
	var bounds=Rect2(Vector2.ZERO,canvas.size)
	canvas.draw_rect(bounds,Color("d6c9aa"))
	canvas.draw_texture_rect(grain,bounds,false,Color(.77,.61,.49,.135))
	canvas.draw_texture_rect(paper,bounds,false,Color("cec3b2"))
	# Pinholes and a crease remain where Li Jia removed the drawing.
	for p in [Vector2(49,31),Vector2(1483,39)]:
		canvas.draw_circle(p+Vector2(-2,4),6.,Color("e2d7b9"))
		canvas.draw_circle(p,5.,Color("5c513f"))
	canvas.draw_line(Vector2(710,6),Vector2(723,1084),Color("71542a14"),6.,true)
	canvas.draw_line(Vector2(716,6),Vector2(729,1084),Color("fff6e437"),3.,true)
	if stage:Pen.byline(canvas,Vector2.ZERO,2.,stage,stroke)
