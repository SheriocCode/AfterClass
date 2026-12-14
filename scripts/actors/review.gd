extends SceneTree
# Isolated preview of the two actual game rigs. No save, checkpoint or story input.
var stage=preload("res://scripts/world/winter.gd").new()
var cam=Camera3D.new()
var key=stage.sun
var edge=DirectionalLight3D.new()
var bg=Environment.new()
var actors=[]
var subject
var stand_set
var info
var pose=0
var angle=-.173
var target_y=.854
var camera_y=.854
var view_height=2.06
var target_height=2.06
var backdrop
var cold=false
var panel
var floor_paint
var test=false
var reviewing=false
func _initialize():
	call_deferred("run")
func run():
	root.title="放学以后    ·    人物预览"
	root.window_input.connect(_input)
	root.add_child(stage)
	stage.kit("Classroom06")
	stage.kit("Kept06")
	stage.kit("Snowgate06")
	stage.shadow_mat.shader=Shader.new()
	stage.shadow_mat.shader.code="""shader_type spatial;
	render_mode unshaded,depth_draw_never;
	void fragment(){
		vec2 q=UV*2.-1.;
		ALBEDO=vec3(.089,.074,.047);
		ALPHA=.67*(1.-smoothstep(.02,.98,length(q)));
	}"""
	stage.shade(.0,.002,.03,1.26,.81)
	stage.batch()
	backdrop=stage.pivot(Vector3.ZERO)
	var mesh=ImmediateMesh.new()
	var set_wall=MeshInstance3D.new()
	backdrop.add_child(set_wall)
	set_wall.mesh=mesh
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in range(-1,25):
		var a=clampf(i/23.,0.,1.)*PI/2.
		var p=Vector3(0,1.86-1.86*cos(a),-1.35-1.86*sin(a))
		if i<0: p.z=4.
		if i>23: p.y=8.
		for s in [-1,1]:
			mesh.surface_set_normal(Vector3(0,cos(a),sin(a)))
			mesh.surface_add_vertex(Vector3(12*s,0,0)+p)
	mesh.surface_end()
	floor_paint=StandardMaterial3D.new()
	floor_paint.cull_mode=BaseMaterial3D.CULL_DISABLED
	floor_paint.roughness=.97
	set_wall.material_override=floor_paint
	set_wall.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(cam)
	cam.environment=bg
	bg.background_mode=Environment.BG_COLOR
	bg.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	bg.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.near=.05
	cam.far=18.
	cam.size=view_height
	cam.current=true
	for sun in [key,edge]: stage.add_child(sun)
	key.rotation_degrees=Vector3(-39.,-36.,0.)
	key.shadow_enabled=true
	key.directional_shadow_max_distance=7.6
	key.shadow_normal_bias=1.28
	key.shadow_blur=2.65
	edge.rotation_degrees=Vector3(-29.,128.,0.)
	set_light()
	stand_set=stage.pivot(Vector3.ZERO)
	stage.module("Companion",Vector3.ZERO,stand_set,Vector3(0,PI,0))
	stage.module("Deskmate",Vector3(0,0,.482),stand_set,Vector3(0,PI,0))
	stage.tin=stage.pivot(Vector3(.039,.838,.47),stand_set)
	stage.module("MintTin",Vector3.ZERO,stage.tin)
	stage.ink("薄 荷 糖",0,.046,.0,.023,"204658",0,-PI*.5,stage.tin)
	stage.book=stage.pivot(Vector3(-.078,1.275,.29))
	stage.book.rotation=Vector3(-1.3,0,.012)
	stage.module("RedSketchbook",Vector3.ZERO,stage.book)
	var xiaoman=preload("res://scripts/actors/xiaoman.gd").new()
	var father=preload("res://scripts/actors/father.gd").new()
	actors=[xiaoman,father]
	for actor in actors:
		stage.add_child(actor)
		actor.make(stage)
		actor.following=false
		if not actor.rig:
			push_error("Asset preview requires both game rigs.")
			quit(1)
			return
	father.gift=stage.pivot(Vector3.ZERO,father)
	stage.module("SweetPotato",Vector3.ZERO,father.gift)
	panel=CanvasLayer.new()
	stage.add_child(panel)
	info=Control.new()
	panel.add_child(info)
	info.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	info.mouse_filter=Control.MOUSE_FILTER_IGNORE
	info.draw.connect(draw_panel)
	choose(0)
	position_camera(1.)
	reviewing=true
	test="--review-test" in OS.get_cmdline_user_args()
	if test: await photos()

func set_light():
	bg.background_color=Color("526072" if cold else "968778")
	floor_paint.albedo_color=Color("455568" if cold else "878078")
	bg.ambient_light_energy=.372 if cold else .413
	bg.ambient_light_color=Color("b9cfef" if cold else "f2f2fa")
	key.light_energy=.427 if cold else .385
	key.light_color=Color("b5d3fa" if cold else "fff7ef")
	edge.light_energy=.421 if cold else .265
	edge.light_color=Color("ffd291" if cold else "e6edff")
	if info: info.queue_redraw()

func draw_panel():
	var dim=info.size
	var ink=Color("fdf7e7")
	var amber=Color("ffd597")
	var s=Color("222326ac")
	var p=Vector2(dim.x*.067,dim.y*.125)
	var right=Vector2(dim.x*.76,dim.y*.125)
	info.draw_line(p-Vector2(0,22),p+Vector2(43,-22),amber,3.)
	var a=actors.find(subject)
	var pose_name=[["站立","抱着画夹","课桌旁","说话"],["站立","递出烤红薯","家长会","说话"]][a][pose]
	var rows=[["放 学 以 后     /     角 色",p+Vector2(0,19),21,amber],["赵小满" if a==0 else "周远的父亲",p+Vector2(0,96),57,ink],[pose_name,p+Vector2(1,153),25,ink]]
	var total=0
	for part in subject.model.find_children("*","MeshInstance3D",true,false):
		for j in part.mesh.get_surface_count():
			var arrays=part.mesh.surface_get_arrays(j)
			total+=arrays[Mesh.ARRAY_INDEX].size()/3
	var bones=subject.rig.skeleton.get_bone_count()
	rows.append([str(total)+"   三角面     /     "+str(bones)+"   骨骼",p+Vector2(1,201),19,ink])
	for i in rows.size():
		var data=rows[i]
		var font=stage.serif if i<3 else stage.sans
		info.draw_string(font,data[1]+Vector2(1,2),data[0],0,-1,data[2],s)
		info.draw_string(font,data[1],data[0],0,-1,data[2],data[3])
	var keys=["左键拖动    旋转","右键拖动    上下移动","滚轮    缩放","空格    切换人物","T    切换姿势","C    脸部 / 全身","L    灯光","R    复位"]
	for i in keys.size():
		info.draw_string(stage.sans,right+Vector2(1,19+i*43),keys[i],0,-1,21,s)
		info.draw_string(stage.sans,right+Vector2(0,17+i*43),keys[i],0,-1,21,ink)
	var foot=Vector2(dim.x*.067,dim.y-61.)
	info.draw_string(stage.sans,foot,"H    隐藏文字           Esc    退出预览",0,-1,19,ink)

func choose(n):
	for i in 2: actors[i].visible=i==n
	subject=actors[n]
	pose=0
	style()
func style():
	stand_set.visible=pose==2
	stage.tin.visible=pose==2 and subject==actors[0]
	actors[0].carry(pose==1)
	actors[0].hold_item="tin" if pose==2 else ""
	actors[1].gift.visible=pose==1
	stage.book.hide()
	subject.stand(pose!=2)
	actors[1].offering=pose==1
	subject.following=pose==3
	subject.speaking=pose==3
	subject.feeling=[.0,.61,-.48,.327][pose]
	angle=-.54 if pose==2 else -.14
	if pose==2 and subject==actors[1]:
		actors[1].model.position.y-=.048
	frame(false)
	info.queue_redraw()

func frame(detail):
	if detail:
		target_height=.476
		target_y=(1.529 if subject==actors[0] else 1.622)+(subject.model.position.y if pose==2 else 0)
	else:
		target_height=1.682 if pose==2 else 2.046
		target_y=.739 if pose==2 else .864

func position_camera(amount):
	camera_y=lerpf(camera_y,target_y,amount)
	view_height=lerpf(view_height,target_height,amount)
	cam.size=view_height
	backdrop.rotation.y=angle
	var centre=Vector3(0,camera_y,.139 if pose==2 else .019)
	cam.position=centre+Vector3(3.4*sin(angle),.233 if pose!=2 else .652,3.4*cos(angle))
	cam.look_at(centre)
func _process(dt):
	if not reviewing: return false
	position_camera(1.-exp(-dt*13.))
	return false
func _input(ev):
	if not reviewing: return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.keycode:
			KEY_Q,KEY_ESCAPE: quit()
			KEY_SPACE: choose(1-actors.find(subject))
			KEY_T:
				pose=(pose+1)%4
				style()
			KEY_C: frame(target_height>.8)
			KEY_L:
				cold=not cold
				set_light()
			KEY_H: panel.visible=not panel.visible
			KEY_R:
				angle=0.
				frame(false)
			KEY_LEFT: angle-=PI*.25
			KEY_RIGHT: angle+=PI*.25
			KEY_F11: root.mode=Window.MODE_WINDOWED if root.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
	if ev is InputEventMouseMotion:
		if ev.button_mask&MOUSE_BUTTON_MASK_LEFT: angle-=ev.relative.x*.008
		if ev.button_mask&MOUSE_BUTTON_MASK_RIGHT: target_y=clampf(target_y+ev.relative.y*target_height/835.,.093,1.77)
	if ev is InputEventMouseButton and ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		target_height=clampf(target_height*(.874 if ev.button_index==MOUSE_BUTTON_WHEEL_UP else 1.144),.294,2.764)

func press(code):
	for state in [true,false]:
		var event=InputEventKey.new()
		event.keycode=code
		event.physical_keycode=code
		event.pressed=state
		Input.parse_input_event(event)
		Input.flush_buffered_events()

func photos():
	for frame in 3: await process_frame
	press(KEY_SPACE)
	press(KEY_T)
	press(KEY_C)
	press(KEY_H)
	press(KEY_L)
	await process_frame
	if subject!=actors[1] or pose!=1 or target_height>=.8 or panel.visible or not cold:
		push_error("Preview key event routing failed")
		quit(1)
		return
	press(KEY_H)
	press(KEY_L)
	press(KEY_R)
	print("REVIEW_KEYS_OK")
	for i in range(2):
		choose(i)
		for j in range(4):
			pose=j
			style()
			if j==3:frame(true)
			position_camera(1.)
			for k in 38:await RenderingServer.frame_post_draw
			if "--review-frames" in OS.get_cmdline_user_args():
				root.get_texture().get_image().save_png("res://.test/pose"+str(i)+str(j)+".png")
			print("POSE ",i," ",j," ",subject.rig.skeleton.get_bone_count())
	print("REVIEW_PASS 8")
	quit()
