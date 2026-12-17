extends RefCounted
# A small heated room at the foot of the school steps.
const P=Vector3(5350.,.0,.0)
const LINE=Vector3(-1.707,1.68,-2.596)
const CHAIR=Vector3(-2.276,.723,.414)
const LOOSE=Vector3(-2.276,.662,1.148)
const GIRL=Vector3(-3.394,.0,-.656)
const HANDS=[0,2,1,3,2,0,1]
const OTHER=[5,4,6,-1,1,0,2]
var root
var parts={}
var fingers=[]
var pegs=[]
var loops=[]
var cord
var roll
var bulb
var time=.0
var embers
var winters=[]
var heat=[]
var blocks=[]
var entries=[]
var faces=[]
var now=false

func ink(g,words,x,y,z,h,c,ry=.0,rx=.0,hand=false):
	var q=g.room.ink(words,x,y,z,h,c,ry,rx,root)
	if hand:q.font=g.ui.press.hand
	return q

func pane(p,width,angle):
	var m=MeshInstance3D.new()
	m.mesh=QuadMesh.new()
	m.mesh.size=Vector2(width,1.147)
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.position=p
	m.rotation.y=angle
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://shaders/porter_glass.gdshader")
	m.material_override=mat
	root.add_child(m)

func flurry(g,p,spread):
	var snow=g.room.flakes.duplicate()
	root.add_child(snow)
	snow.position=p
	snow.emission_box_extents=spread
	snow.direction=Vector3(-.22,-1.,-.079)
	snow.gravity=Vector3(.048,-.117,-.033)
	snow.amount=477
	snow.lifetime=7.5
	snow.preprocess=6.1
	snow.mesh=snow.mesh.duplicate()
	var mat=snow.mesh.material.duplicate()
	mat.albedo_color=Color("c7cdd5")
	snow.mesh.material=mat
	snow.show()
	winters.append(snow)

func safety(g,x,z,w,d,y=1.458,h=2.93):
	blocks.append(g.room.solid(P.x+x,y,z,w,h,d))

func build(g):
	if root:return
	root=g.room.load_set("Porter08")
	g.add_child(root)
	root.process_mode=Node.PROCESS_MODE_PAUSABLE
	root.position=P
	for part in root.find_children("*","MeshInstance3D",true,false):parts[part.name]=part
	for i in 7:
		var a=parts["Glove"+str(i)]
		fingers.append(a)
		pegs.append(a.position)
	for i in 12:loops.append(parts["Hank"+str(i)])
	roll=parts.WoolBall
	# The running thread is the only piece whose length changes continuously.
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("b24d34")
	mat.roughness=.97
	for i in 11:
		var section=MeshInstance3D.new()
		var stick=CylinderMesh.new()
		stick.radial_segments=7
		stick.rings=1
		stick.top_radius=.0046
		stick.bottom_radius=.0046
		stick.height=1.
		stick.material=mat
		section.mesh=stick
		section.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(section)
		heat.append(section)
	safety(g,.0,.0,8.54,6.229,-.097,.194)
	for signum in [-1.,1.]:
		safety(g,4.207*signum,0.,.251,6.141)
		safety(g,.0,2.983*signum,8.67,.262)
	for b in [[-1.65,-2.774,2.715,.526],[-.368,-2.755,.547,.397],[-3.84,-2.481,.257,.298],
			[3.675,.274,1.02,2.309],[2.937,-1.951,.914,.918],[3.732,-2.158,.59,.655],
			[3.082,2.631,.616,.529],[-1.951,2.556,2.706,.361],[-2.276,.426,1.563,.558],
			[-3.619,2.137,.558,.479],[1.449,2.898,1.384,.311],[.317,2.787,.554,.263]]:
		safety(g,b[0],b[1],b[2],b[3])
	pane(Vector3(-.934,2.047,-3.063),5.124,.0)
	pane(Vector3(-4.253,2.047,-.328),3.316,PI*.5)
	flurry(g,Vector3(-.433,5.18,-8.4),Vector3(6.4,.64,4.21))
	flurry(g,Vector3(-7.667,5.18,-.644),Vector3(2.326,.57,4.461))
	bulb=g.room.lamp(-1.672,2.387,-1.221,1.927,"ffd499",5.694,root)
	bulb.shadow_enabled=true
	bulb.shadow_bias=.029
	bulb.shadow_normal_bias=.52
	g.room.lamp(2.271,2.424,.844,1.73,"ffdc9e",5.226,root)
	g.room.lamp(-.831,1.641,-2.827,.341,"efd8aa",2.717,root)
	g.room.lamp(-3.083,1.848,.982,.863,"f4deae",3.442,root)
	embers=g.room.lamp(2.911,.378,-1.476,.463,"ff9645",1.96,root)
	g.room.lamp(3.381,1.533,.073,.31,"ffe4ae",2.041,root)
	g.room.lamp(-3.703,1.887,-3.749,.54,"92afc7",4.817,root)
	g.room.lamp(-6.86,4.,-7.3,1.87,"ffd099",6.07,root)
	labels(g)
	contact(g)

func labels(g):
	ink(g,"高 二    家 长 会",1.442,2.578,2.866,.115,"365248",PI)
	ink(g,"交 回 执",.343,1.314,2.738,.062,"7e2e27",PI)
	ink(g,"等 人 来 领",-.967,2.131,2.821,.063,"e5d9b2",PI,.0,true)
	ink(g,"手 套    晾 干 自 取",-1.689,1.271,-2.951,.064,"eee4c9",.0,.0,true)
	ink(g,"送  东  西  的  家  长  请  登  记",4.075,2.686,.23,.081,"773627",-PI*.5)
	ink(g,"三  班",3.841,1.456,.254,.051,"363637",-PI*.5,.0,true).rotation.z=.161
	for i in 7:
		ink(g,"一二三四五六七"[i],3.872,2.353-i*.168,-.837,.062,"efdeae",-PI*.5,.0,true)
	ink(g,"二 〇 〇 〇 年", -4.053,2.269,1.983,.077,"efddb5",PI*.5)
	ink(g,"十二月",-4.011,2.011,1.983,.079,"88332b",PI*.5)
	ink(g,"15",-4.011,1.806,1.983,.287,"362e27",PI*.5)
	ink(g,"星 期 五",-4.011,1.497,1.983,.062,"453326",PI*.5)
	ink(g,"晚   报",3.643,.828,-.491,.029,"433322",-1.455,-PI*.5)
	var names=[["送到班级","家长姓名","物件"],["高一四班","许梅","棉鞋"],["高三一班","梁志刚","保温杯"],["高一三班","付梅","眼镜"],["高二二班","齐来春","门钥匙"],["高二五班","赵月","米饭"],["高二三班","远万平","烤红薯"],["","",""]]
	for i in names.size():
		for j in 3:
			var dx=[-.146,-.013,.132][j]
			var label=ink(g,names[i][j],3.637-.032*i-.089*dx,.856,.066+dx,.018 if i else .021,"2f4053" if i else "81392c",-1.66,-PI*.5,i!=0)
			if i==7:entries.append(label)

func contact(g):
	var shade=[[3.503,.241,2.161,3.414],[-1.764,2.538,3.699,1.021],[-3.662,2.165,.893,.827],
		[-2.214,.446,2.782,.972],[-1.836,-2.49,3.788,1.186],[-3.394,-.655,.798,.587],
		[2.946,-1.997,1.846,1.496],[3.682,-2.11,1.438,1.156],[-3.821,-2.444,.548,.537],[3.1,2.55,1.127,.746]]
	for s in [-1.,1.]:
		for j in [-1.,1.]:
			for i in [-1.,1.]:
				shade.append([-2.276+s*.542+j*.191,.414+i*.194,.288,.237])
		shade.append([-2.276+s*.542,.42,.977,.886])
		shade.append([s*4.146,.0,1.188,9.44])
		shade.append([.0,s*2.989,12.049,.974])
	var mats=MultiMesh.new()
	mats.transform_format=MultiMesh.TRANSFORM_3D
	mats.mesh=PlaneMesh.new()
	mats.instance_count=shade.size()
	for i in shade.size():
		var r=shade[i]
		mats.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(r[2]*.5,1.,r[3]*.5)),Vector3(r[0],.004,r[1])))
	var shadows=MultiMeshInstance3D.new()
	shadows.multimesh=mats
	shadows.material_override=g.room.shadow_mat
	shadows.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(shadows)

# Interpolate between the same 54 vertices as the Blender weave.
func point_on_wrap(n,j):
	var a=TAU*j/54.
	var x=.383*pow(absf(sin(a)),.268)*signf(sin(a))
	var dz=.221*pow(absf(cos(a)),.268)
	var dy=.005*n+.006*sin(2.537*n)-.088*pow(cos(a),4.)+.004*cos(3.*a+n)
	return CHAIR+Vector3(x,dy,dz)

func yarn_at(n,f):
	var j=asin(pow(absf(f),1./.268)*signf(f))*54./TAU
	var i=floori(j)
	return point_on_wrap(n,i).lerp(point_on_wrap(n,i+1),j-i)

func thread(a,b,sag,flex=.0,post=null):
	var last=a
	for i in heat.size():
		var k=heat[i]
		var bend=3 if post!=null else 0
		var t=maxf(.0,(i+1.-bend)/(heat.size()-bend))
		var from=a if post==null else post
		var tip=from.lerp(b,t)+Vector3(flex*sin(t*5.)*sin(PI*t),-sag*4.*t*(1.-t),.0)
		if i<bend:tip=a.lerp(post,(i+1.)/bend)
		var distance=last.distance_to(tip)
		k.visible=distance>.001
		if k.visible:
			var axis=(tip-last)/distance
			var z=axis.cross(Vector3.RIGHT if absf(axis.x)<.9 else Vector3.FORWARD).normalized()
			k.transform=Transform3D(Basis(axis.cross(z),axis*distance,z),(last+tip)*.5)
		last=tip

func arrange(r):
	for j in 7:
		var kind=HANDS[j]
		var f=fingers[j]
		f.position=pegs[j]
		f.rotation=Vector3.ZERO
		f.visible=kind not in r.get("porter_pairs",[]) and (kind!=3 or r.get("porter_spare","")!="bag")
		if kind==3 and r.get("porter_spare","")=="nail":
			f.position=Vector3(2.062,1.532,2.77)
			f.rotation.y=PI
	parts.HotWater.visible=r.get("porter_spare","")=="bag"
	var n=r.get("porter_loops",0)
	for i in loops.size():loops[i].visible=i>=n
	roll.rotation=Vector3(.041*n,.41*n,.129*n)
	roll.scale=Vector3.ONE*(.243+.047*n)
	roll.position=Vector3(-1.819,.577+.005*n,.56)
	if n<12:thread(yarn_at(n,.786),roll.position,.018)
	else:
		for k in heat:k.hide()
	for i in 3:entries[i].text=["高二三班","吴秋兰","手套"][i] if r.has("porter_signed") else ""

func clip(g,id):
	match id:
		"rack":view(g,LINE+Vector3(.0,-.123,1.231),LINE-Vector3.UP*.146,49.)
		"yarn":view(g,CHAIR+Vector3(.251,.827,1.412),CHAIR+Vector3(.0,-.087,.16),47.)
		"mug":view(g,Vector3(-1.637,.834,1.993),Vector3(-1.783,.547,2.463),32.)
		"hook":view(g,Vector3(1.924,1.512,2.146),Vector3(2.049,1.408,2.773),39.)
		"log":view(g,Vector3(3.126,1.262,.151),Vector3(3.502,.836,.07),33.)
		"cubby":view(g,Vector3(2.917,1.547,.119),Vector3(3.961,1.665,.041),46.)
		"phone":view(g,Vector3(2.915,1.293,1.134),Vector3(3.554,.891,.947),38.)
		"gift":view(g,Vector3(3.022,1.357,-.548),Vector3(3.533,.862,-.528),36.)
		"steps":view(g,Vector3(-.102,1.805,-2.341),Vector3(.365,5.177,-19.31),39.)
		"desk":view(g,Vector3(2.26,1.629,-.861),Vector3(3.654,1.056,.382),46.)

func view(g,from,at,fov):
	g.hold_view(P+from-Vector3.UP*1.58,P+at,fov)

func enter(g):
	build(g)
	now=true
	time=.0
	root.show()
	for o in blocks:o.set_deferred("disabled",false)
	for emitter in winters:emitter.emitting=true
	g.late=true
	g.dad.hide()
	g.dad.following=false
	g.dad.gift.hide()
	for parent in g.room.parents:parent.hide()
	g.room.hide()
	g.mist.hide()
	g.ui.lens.set_shader_parameter("fright",.0)
	g.ui.lens.set_shader_parameter("cold",.19)
	g.room.env.background_color=Color("62728a")
	g.room.env.fog_light_color=Color("485770")
	g.room.env.fog_density=.0185
	g.room.env.ambient_light_color=Color("adb4c4")
	g.room.env.ambient_light_energy=.342
	g.room.enamel.set_shader_parameter("breeze",.0)
	g.girl.position=P+GIRL
	g.girl.rotation.y=1.686
	g.girl.stand(true)
	g.girl.hold_item=""
	g.girl.following=true
	g.girl.feeling=.324
	g.girl.show()
	g.girl.update_contact()
	g.snd.air.volume_db=-32.
	g.snd.hum.volume_db=-36.
	if not g.snd.bank.has("coals"):g.snd.bank.coals=g.snd.synth("coals")
	cord=g.snd.loop("coals",-35.)
	g.focusing=false
	g.ui.date_card="六    第七排    ·    传达室"
	g.ui.date_time=4.2
	g.place(P+Vector3(1.468,.0,2.191),P+Vector3(-1.156,1.184,-1.369))
	arrange(g.read)

func tick(g,dt):
	time+=dt
	parts.SecondsNeedle.rotation.z=TAU*(floorf(time)+38.)/60.
	embers.light_energy=.421+.05*sin(2.7*time)+.038*cos(6.944*time)
	if g.ui.game==null and parts.Glove3.visible:
		parts.Glove3.rotation.z=.024*sin(time*2.01)
	if g.focusing or g.ui.game or g.ui.caption!="":return
	var dst=g.player.position-P
	if is_instance_valid(cord):cord.volume_db=-29.-clampf(dst.distance_to(Vector3(2.872,.414,-1.845))*2.14,1.,16.)
	var text=""
	if dst.z< -1.12 and dst.x< -.47 and not g.read.has("porter_spare"):text="陈小满    你帮我看看，这两只像不像一家的？"
	elif dst.x< -1.18 and dst.z>.594 and not g.read.has("porter_thread"):text="陈小满    椅子别挪，线缠着呢。"
	elif dst.x>2. and not g.read.has("porter_log"):text="门房师傅    名字写在第七排。"
	if text!="" and text not in faces:
		faces.append(text)
		g.ui.tip(text,3.9)

func leave(g):
	if not now:return
	now=false
	for s in winters:s.emitting=false
	for shape in blocks:shape.set_deferred("disabled",true)
	if is_instance_valid(cord):cord.queue_free()
	root.hide()
	g.girl.hide()
	g.girl.following=false
	g.room.show()
	g.focusing=false
	g.ui.date_time=.0
	g.ui.hint_time=.0
