extends "res://scripts/actors/review.gd"
# Same rest pose from the front and in profile. Also check expression handles
# on an isolated face, including the junction between the neck and the collar.
var suffix=""
func _initialize():call_deferred("faces")
func faces():
	run()
	root.size=Vector2i(960,660)
	panel.visible=false
	suffix="prev" if "--previous" in OS.get_cmdline_user_args() else "fix"
	for who in range(2):
		choose(who)
		subject.following=false
		subject.set_process(false)
		subject.rig.skeleton.reset_bone_poses()
		if who==0:
			subject.rig.eye_material.set_shader_parameter("aperture",.918)
		frame(true)
		target_y-=.032
		target_height=.462
		angle=0.
		await take(who,"front")
		angle=1.03
		await take(who,"side")
		angle=.23
		target_height=.334
		target_y+=.035
		var skin=subject.rig.skin
		if suffix=="prev":
			var old=skin.material_override
			var draw=ShaderMaterial.new()
			draw.shader=Shader.new()
			draw.shader.code="""shader_type spatial;
			render_mode unshaded;
			void fragment(){
				vec2 f=vec2(UV2.x-.5,.5-UV2.y)/3.;
				vec2 e=vec2(abs(f.x+.0039)-.0334,f.y);
				float lid=length(e/vec2(.019,.008));
				ALBEDO=vec3(COLOR.r,clamp(.5+f.y*3.,.0,1.),COLOR.b);
				if (lid<1.)ALBEDO=vec3(.2,1.,.8);
			}"""
			skin.material_override=draw
			await take(who,"uv")
			skin.material_override=old
		else:
			for key in ["Worry","Warmth","Lids"]:
				var id=skin.find_blend_shape_by_name(key)
				assert(id>=0)
				skin.set_blend_shape_value(id,1.)
				skin.material_override.set_shader_parameter("close_eyes",1. if key=="Lids" else 0.)
				if who==0:subject.rig.eye_material.set_shader_parameter("aperture",0. if key=="Lids" else .846)
				await take(who,key)
				skin.set_blend_shape_value(id,0.)
		subject.set_process(true)
	print("PORTRAITS_PASS")
	quit()
func take(who,label):
	position_camera(1.)
	for k in 7:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+suffix+str(who)+label+".png")
