extends MeshInstance3D
# Finger marks are stored in UV space, so the same marks remain on this pane at dusk.
var marks=Image.create(512,640,false,Image.FORMAT_RGBA8)
var tex
var held=false
var previous=Vector2(-1,-1)
var strokes=0
var origin:Vector3
var saved_yaw:float
var saved_pitch:float
var open=false
var game
var late_visit=false
var sill=preload("res://scripts/play/breath.gd").new()

func prep(g):
	game=g
	visible=false
	mesh=QuadMesh.new()
	mesh.size=Vector2(1.02,1.375)
	rotation.y=PI/2
	position=Vector3(-3.92,1.877,1.819)
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tex=ImageTexture.create_from_image(marks)
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
	render_mode unshaded, cull_disabled, depth_draw_never;
	uniform sampler2D lines : filter_linear;
	uniform float drawn = 1.;
	uniform vec3 haze : source_color = vec3(.82,.85,.86);
	float hash(vec2 p){return fract(sin(dot(p,vec2(13.414,73.89)))*4774.16);}
	void fragment(){
		float f=texture(lines,UV).a*(1.-smoothstep(drawn,drawn+.04,UV.x));
		float speckle=hash(floor(UV*550.));
		float w=sin(UV.x*340.+sin(UV.y*8.));
		ALBEDO=mix(haze,vec3(.06,.092,.11),f*.87);
		vec2 border=min(UV,1.-UV);
		float rim=smoothstep(.0,.047,min(border.x,border.y)+.01*speckle);
		ALPHA=rim*(.47+.12*speckle+.027*w+.23*f);
	}"""
	mat.set_shader_parameter("lines",tex)
	material_override=mat

func stamp(p,r,c):
	var center=Vector2i(p)
	for y in range(-r,r+1):
		var half=int(sqrt(maxi(0,r*r-y*y)))
		marks.fill_rect(Rect2i(center.x-half,center.y+y,half*2+1,1),c)

func stroke(a,b,r=4,c=Color.WHITE):
	var n=int(a.distance_to(b)/3.)+1
	for i in n+1: stamp(a.lerp(b,float(i)/n),r,c)

func bicycle():
	for x in [142,368]:
		var center=Vector2(x,465)
		for i in 48:
			var a=TAU*i/48.
			var b=TAU*(i+1)/48.
			stroke(center+Vector2.from_angle(a)*(78.+2.*sin(a*5.)),center+Vector2.from_angle(b)*(78.+2.*sin(b*5.)))
	for line in [[[142,465],[204,367],[254,465],[142,465]],[[204,367],[324,367],[254,465]],[[368,465],[308,317],[342,309]],[[183,364],[218,359]],[[68,365],[171,365],[143,458]]]:
		for i in line.size()-1:
			stroke(Vector2(line[i][0],line[i][1]),Vector2(line[i+1][0],line[i+1][1]))
	tex.update(marks)
	material_override.set_shader_parameter("drawn",0.)
	var reveal=create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	reveal.tween_property(material_override,"shader_parameter/drawn",1.,1.06)

func enter(revisit):
	late_visit=revisit
	open=true
	show()
	held=false
	origin=game.player.position
	saved_yaw=game.player.rotation.y
	saved_pitch=game.eye.rotation.x
	game.player.velocity=Vector3.ZERO
	game.player.position=Vector3(position.x+1.5,.297,position.z)
	game.player.rotation.y=PI*.5
	game.eye.rotation.x=0
	game.eye.position.y=1.58
	game.eye.fov=57
	game.ui.drawing=true
	game.ui.revisit=revisit
	if revisit and game.phase=="lastglass":sill.begin(game)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func leave():
	sill.close(game)
	open=false
	held=false
	game.player.position=origin
	game.player.rotation.y=saved_yaw
	game.eye.rotation.x=saved_pitch
	game.eye.fov=66
	game.ui.drawing=false
	if not game.testing: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	game.snd.fx("paper",-16,.75)
	game.advance()

func event(ev,key):
	if sill.open and sill.input(game,ev,key):return
	if key in [KEY_E,KEY_ENTER,KEY_SPACE]:
		leave()
		return
	if ev is InputEventMouseButton and ev.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
		held=ev.pressed
		previous=Vector2(-1,-1)
		if held: game.snd.fx("paper",-19,1.3)
	if not held or not ev is InputEventMouse: return
	var half_pane=Vector3(0,mesh.size.y,mesh.size.x)*.5
	var a=game.eye.unproject_position(global_position+half_pane)
	var b=game.eye.unproject_position(global_position-half_pane)
	var uv=(ev.position-a)/(b-a)
	if uv.x<0 or uv.x>=1 or uv.y<0 or uv.y>=1:
		previous=Vector2(-1,-1)
		return
	var pt=uv*Vector2(512,640)
	var erase=ev.button_mask&MOUSE_BUTTON_MASK_RIGHT
	stroke(pt if previous.x<0 else previous,pt,12 if erase else 6,Color.TRANSPARENT if erase else Color.WHITE)
	previous=pt
	strokes+=1
	tex.update(marks)
