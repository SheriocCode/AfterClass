extends Node3D
# Common modelling primitives. Static parts are packed by mesh into instanced draws.
var serif := SystemFont.new()
var sans := SystemFont.new()
var shapes := {}
var paints := {}
var groups := {}
var surface:=ShaderMaterial.new()
var grain_map:ImageTexture
var glass:ShaderMaterial
const PANEL=["133832","214239"]
const TRIM=["704128","795233","8b5d38","9e6838","835236","a86c41","714027","754328","905837","ab7744","764a2e","a07948","6c422d","60332d","4d2622"]
func kind(size,c):
	if c in PANEL: return 4.
	if c in wood or c in TRIM: return 1.
	if size.x>.6 and size.z>.6 and size.y<.25: return 3.
	if size.length()>1.7 and size.y>.4: return 2.
	return 0.

var fixtures := StaticBody3D.new()
var wood := ["b67d4a","ac7142","cd935a","b98250","c58c50"]
var rand := RandomNumberGenerator.new()
var light_mat := StandardMaterial3D.new()
var rng_seed := 20141212

func _init():
	serif.font_names = PackedStringArray(["KaiTi","STKaiti","Noto Serif SC","SimSun"])
	sans.font_names = PackedStringArray(["Microsoft YaHei","Noto Sans SC","SimHei"])
	rand.seed = rng_seed
	var n = FastNoiseLite.new()
	n.seed=rng_seed
	n.frequency=.047
	n.fractal_octaves=5
	var img = n.get_seamless_image(512,512)
	img.generate_mipmaps()
	grain_map=ImageTexture.create_from_image(img)
	surface.shader=preload("res://shaders/surface.gdshader")
	surface.set_shader_parameter("grain_map",grain_map)
	enamel.shader=preload("res://shaders/enamel.gdshader")
	enamel.set_shader_parameter("grain_map",grain_map)
	add_child(fixtures)
	shapes["b"] = BoxMesh.new()
	var ball := SphereMesh.new()
	ball.radial_segments = 10
	ball.rings = 5
	shapes["s"] = ball
	# Rounded satchels and padded coat pockets.
	var data=ball.get_mesh_arrays()
	var points=data[Mesh.ARRAY_VERTEX]
	var normals=data[Mesh.ARRAY_NORMAL]
	for j in points.size():
		var v=points[j]*2.
		var p=Vector3(signf(v.x)*pow(absf(v.x),.43),signf(v.y)*pow(absf(v.y),.43),signf(v.z)*pow(absf(v.z),.43))
		points[j]=p*.5
		normals[j]=(p*p*p).normalized()
	data[Mesh.ARRAY_VERTEX]=points
	data[Mesh.ARRAY_NORMAL]=normals
	var padded=ArrayMesh.new()
	padded.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	shapes["pad"]=padded
	var cylinder := CylinderMesh.new()
	cylinder.height = 1
	cylinder.radial_segments = 8
	cylinder.rings = 0
	shapes["c"] = cylinder
	var round_face=cylinder.duplicate()
	round_face.radial_segments=40
	shapes["disk"]=round_face
	light_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	light_mat.albedo_color = Color("ffebc4")

func pivot(at:Vector3, parent=self):
	var n := Node3D.new()
	parent.add_child(n)
	n.position = at
	return n

func paint(c):
	if not paints.has(c):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(c)
		m.roughness = 0.87
		paints[c] = m
	return paints[c]

func part(k:String, pos:Vector3, size:Vector3, col:String, parent=null, rot:=Vector3.ZERO):
	var xf := Transform3D(Basis.from_euler(rot).scaled_local(size),pos)
	if parent == null:
		if not groups.has(k): groups[k] = []
		groups[k].append([xf,Color(col),kind(size,col)])
		return
	var node := MeshInstance3D.new()
	node.mesh = shapes[k]
	node.material_override = paint(col)
	parent.add_child(node)
	node.transform = xf
	return node

func batch():
	for k in groups:
		var inst := MultiMeshInstance3D.new()
		add_child(inst)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = shapes[k]
		mm.instance_count = groups[k].size()
		for i in mm.instance_count:
			var d = groups[k][i]
			mm.set_instance_transform(i,d[0])
			mm.set_instance_color(i,d[1])
			mm.set_instance_custom_data(i,Color(d[2],0,0,1))
		inst.multimesh = mm
		inst.material_override = surface
	groups.clear()

func box(x,y,z,w,h,d,c,par=null,rot:=Vector3.ZERO):
	return part("b",Vector3(x,y,z),Vector3(w,h,d),c,par,rot)

func oval(x,y,z,w,h,d,c,par=null,rot:=Vector3.ZERO):
	return part("s",Vector3(x,y,z),Vector3(w,h,d),c,par,rot)

func tube(a:Vector3,b:Vector3,width,c,par=null):
	var u = (b-a).normalized()
	var q = Quaternion(Vector3.UP,u)
	return part("disk" if width>.285 else "c",(a+b)/2,Vector3(width,a.distance_to(b),width),c,par,q.get_euler())

func solid(x,y,z,w,h,d):
	var shape := BoxShape3D.new()
	shape.size = Vector3(w,h,d)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(x,y,z)
	fixtures.add_child(collider)
	return collider

func ink(words:String,x,y,z,height,c="fff3dc",ay=0.0,ax=0.0,par=self):
	var label := Label3D.new()
	label.font = serif
	label.font_size = 80
	label.pixel_size = height/80.0
	label.text = words
	label.modulate = Color(c)
	label.outline_size = 0
	label.double_sided = false
	label.position = Vector3(x,y,z)
	label.rotation = Vector3(ax,ay,0)
	label.shaded = true
	par.add_child(label)
	return label

func lamp(x,y,z,power,hue,radius,par=self):
	var light := OmniLight3D.new()
	light.light_color = Color(hue)
	light.light_energy = power
	light.omni_range = radius
	light.omni_attenuation = 1.3
	light.position = Vector3(x,y,z)
	par.add_child(light)
	return light

func pick(a):
	return a[rand.randi_range(0,a.size()-1)]

# PAL / UV finish palette is shared by all of the 0.6 Blender sets.
var enamel:=ShaderMaterial.new()
var library:={}
var repeats:={}
func load_set(path:String):
	var doc:=GLTFDocument.new()
	var state:=GLTFState.new()
	if doc.append_from_file("res://assets/scenes/"+path+".glb",state)!=OK:
		push_error("Missing scenery "+path)
		return null
	var root=doc.generate_scene(state)
	for part in root.find_children("*","MeshInstance3D",true,false):
		part.material_override=enamel
	return root

func kit(path:String):
	var root=load_set(path)
	if not root: return
	for part in root.find_children("*","MeshInstance3D",true,false):
		library[part.name]=part.mesh
	root.free()

func module(id:String,at:Vector3,parent:Node3D,rot:=Vector3.ZERO):
	var part:=MeshInstance3D.new()
	part.mesh=library[id]
	part.material_override=enamel
	part.name=id
	parent.add_child(part)
	part.position=at
	part.rotation=rot
	return part

func repeat_module(id:String,at:Vector3,angle:=0.0,scale_factor:=1.0,width:=1.):
	if not repeats.has(id): repeats[id]=[]
	repeats[id].append(Transform3D(Basis(Vector3.UP,angle).scaled_local(Vector3(width,1,1)*scale_factor),at))

func flush_modules(parent:Node3D):
	for key in repeats:
		var node:=MultiMeshInstance3D.new()
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=library[key]
		mm.instance_count=repeats[key].size()
		for i in mm.instance_count: mm.set_instance_transform(i,repeats[key][i])
		node.multimesh=mm
		node.name=key
		node.material_override=enamel
		parent.add_child(node)
	repeats.clear()

# A single offscreen lettering pass for each inscription. Geometry is shared by every row.
func plate_material(words):
	var vp=SubViewport.new()
	vp.size=Vector2i(640,200)
	vp.disable_3d=true
	vp.transparent_bg=true
	vp.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(vp)
	var label=Label.new()
	label.add_theme_font_override("font",serif)
	label.add_theme_font_size_override("font_size",102)
	label.text=words
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label.size=Vector2(vp.size)
	vp.add_child(label)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://shaders/callboard.gdshader")
	mat.set_shader_parameter("letters",vp.get_texture())
	mat.set_shader_parameter("hall",words.contains("37"))
	mat.set_shader_parameter("dust",grain_map)
	return mat

func name_row(poses,mat,parent,extension=0.):
	var row=MultiMeshInstance3D.new()
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=library["NamePost"]
	mm.instance_count=poses.size()
	for i in poses.size():
		mm.set_instance_transform(i,poses[i])
		mm.set_instance_custom_data(i,Color(extension,0,0,1))
	row.multimesh=mm
	row.material_override=mat
	row.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	row.extra_cull_margin=.92
	parent.add_child(row)
	return row
