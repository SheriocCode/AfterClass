extends "res://scripts/winter.gd"
# Objects are authored at metric scale. Random wear uses its own stream.
var specks
var panes=[]
var old_paint=["524842","8d7653","b6976f","826048","786247"]
var ropes=[]
var school_sign
var lamp_glass=[]
var hall_shade
var season:=0.
var air_t=0.

func satchel(x,z,c):
	var h=rand.randf_range(.57,.67)
	var a=Color(c).darkened(.28).to_html(false)
	var strap=pick(["60453e","1c242c","313739"])
	var piping=pick(["b59265","b1b7b3","6e7b83","563736"])
	part("pad",Vector3(x,h,z+.745),Vector3(.361,.443,.218),c)
	part("pad",Vector3(x,h-.08,z+.859),Vector3(.324,.2,.069),a)
	part("pad",Vector3(x,h+.08,z+.85),Vector3(.316,.073,.03),c)
	box(x,h-.026,z+.893,.255,.009,.008,piping)
	box(x+.097,h-.046,z+.902,.011,.042,.006,"a49471",null,Vector3(0,0,.18))
	box(x,h+.079,z+.867,.091,.037,.005,"c1ac83")
	box(x,h+.079,z+.871,.066,.009,.004,"554e45")
	for s in [-1,1]:
		tube(Vector3(x+s*.11,h+.172,z+.712),Vector3(x+s*.13,.884,z+.62),.028,strap)
		box(x+s*.13,.874,z+.61,.044,.016,.071,strap)
		box(x+s*.126,.696,z+.574,.037,.36,.012,strap,null,Vector3(-.11,0,.028*s))
		box(x+s*.126,.62,z+.567,.043,.032,.015,"797367")
		oval(x+s*.166,h-.09,z+.762,.077,.197,.157,a)
		box(x+s*.161,h+.043,z+.821,.011,.186,.014,piping)
	if rand.randf()<.27:
		tube(Vector3(x+.19,h-.05,z+.76),Vector3(x+.19,h+.094,z+.76),.067,"abb7a4")
		tube(Vector3(x+.19,h+.094,z+.76),Vector3(x+.19,h+.116,z+.76),.052,"74342c")

func detail_desk(x,z,special):
	for i in [-1,1]:
		for j in [-1,1]:
			oval(x+i*.29,.796,z+j*.192,.012,.002,.012,"6b5846")
		oval(x+i*.173,.794,z+.629,.016,.018,.005,"645644")
		box(x+i*.28,.246,z+.176,.025,.026,.022,"56534b")
	box(x,.732,z+.214,.643,.023,.024,"6e4834")
	for j in rand.randi_range(2,9):
		var px=x+rand.randf_range(-.28,.28)
		var pz=z+rand.randf_range(-.205,.204)
		box(px,.796,pz,rand.randf_range(.022,.113),.0006,.0018,pick(old_paint),null,Vector3(0,rand.randf_range(-.68,.68),0))
	for j in rand.randi_range(0,5):
		box(x+rand.randf_range(-.29,.29),rand.randf_range(.751,.79),z+.2382,rand.randf_range(.014,.068),.004,.001,pick(old_paint))
	if special: return
	if rand.randf()<.36:
		var dx=x-.153
		part("pad",Vector3(dx,.818,z+.141),Vector3(.245,.042,.079),pick(covers))
		box(dx,.84,z+.141,.191,.005,.008,"99876e")
		box(dx-.078,.846,z+.15,.012,.009,.024,"554943")
	if rand.randf()<.34:
		var bx=x+.113
		box(bx,.815,z-.036,.121,.016,.174,"dbbf8e")
		box(bx,.825,z-.036,.123,.004,.177,pick(["aba88a","cab498","abc2bb"]))
		box(bx-.051,.827,z-.036,.004,.002,.17,"4e5953")
		box(bx+.01,.828,z-.068,.054,.002,.012,"695c4d")
		for j in 3:
			box(bx+.008,.828,z+.009+j*.011,.066,.002,.0015,"6a4d31")

func dress():
	rand.seed=141212
	for row in 6:
		for x in [-2.45,0,2.45]:
			for side in [-1,1]: detail_desk(x+.345*side,-2.65+row*1.38,row==2 and x<0)
	for x in [-2.45,0,2.45]:
		box(x,3.537,0,.023,.02,9.93,"9e9581")
		for z in [-2.6,2.6]:
			box(x,3.51,z,.121,.048,.092,"868073")
	for z in [-1.75,1.75]:
		box(0,3.424,z,8,.247,.209,"e0d4b9")
	for x in [-1.23,1.23]:
		tube(Vector3(x,3.55,0),Vector3(x,3.05,0),.036,"575445")
		tube(Vector3(x,2.97,0),Vector3(x,3.108,0),.277,"777862")
		oval(x,2.978,0,.272,.098,.271,"656451")
		for i in 3:
			var a=i*TAU/3+.6*x
			box(x+.372*cos(a),3.018,-.372*sin(a),.55,.017,.128,"817f68",null,Vector3(.106,a,0))
	for x in [-3.57,3.57]:
		box(x,2.933,-4.715,.409,.524,.373,"523a28")
		box(x,2.933,-4.517,.361,.474,.028,"2c2920")
		for j in 10: box(x,2.762+j*.039,-4.498,.344,.012,.027,"8e806b")
		box(x,3.38,-4.87,.021,.335,.023,"72675b")
	for j in range(0,12):
		var z=-4.68+j*.86
		box(-3.825,3.111,z,.19,.022,.025,"84806e")
	box(-3.74,3.091,0,.023,.027,9.88,"73756a")
	for z in [-4.48,-2.13,.49,3.14]:
		for j in 6:
			box(-3.78,2.964,z+j*.035,.067,.201,.027,"829d8a")
	for z in [-2.91,.71,4.31]:
		plant(-3.90,1.133,z)
	# Teacher's table, homework and chalk
	for j in 11:
		box(-.46,1.106+j*.014,-3.91,.322,.013,.232,pick(pages))
		box(-.46,1.112+j*.014,-3.91,.326,.002,.237,pick(covers))
	box(-.47,1.255,-3.9,.092,.005,.057,"f6d9a6")
	mug(.627,1.101,-4.)
	box(.857,1.127,-3.823,.042,.047,.14,"435048")
	ink("高二语文",.3,1.173,-3.82,.045,"d2bc94",0,-PI/2)
	box(.78,1.126,-4.646,.17,.057,.083,"36433e")
	box(.78,1.161,-4.646,.169,.024,.083,"977d4f")
	for j in 2:
		box(-1.67+j*.244,1.153,-4.641,.211,.102,.109,"ab4340")
		box(-1.67+j*.244,1.204,-4.641,.206,.001,.101,"cdbfa1")
		ink("粉 笔",-1.67+j*.244,1.156,-4.584,.044)
	# Extension pipes and a well-used duty corner
	for y in [.23,.81]:
		tube(Vector3(-3.78,y,-4.65),Vector3(-3.78,y,4.7),.065,"877e69")
		for z in [-2.62,.04,2.55]:
			tube(Vector3(-3.78,y,z-.043),Vector3(-3.78,y,z+.043),.09,"6d5944")
	for i in [-1,1]:
		tube(Vector3(-3.77,0,4.62+i*.103),Vector3(-3.77,3.57,4.62+i*.103),.083,"c2b6a0")
		for y in [.14,.8,2.5]: box(-3.824,y,4.62+i*.103,.165,.037,.103,"6e6b5e")
	for j in 3:
		var x=3.22+j*.17
		tube(Vector3(x,.235,4.486),Vector3(x-.12,1.65+j*.086,4.79),.032,"9a6843")
		for k in 12:
			tube(Vector3(x+rand.randf_range(-.12,.12),.021,4.47+rand.randf_range(-.04,.04)),Vector3(x,.295,4.51),.029,pick(["907342","998352","c2a062"]))
		box(x,.237,4.51,.092,.057,.092,"8e3830")
	tube(Vector3(2.86,.025,4.46),Vector3(2.86,.408,4.46),.37,"2d6966")
	tube(Vector3(2.86,.381,4.46),Vector3(2.86,.42,4.46),.39,"538278")
	tube(Vector3(2.86,.421,4.46),Vector3(2.86,.426,4.46),.353,"193331")
	# Calendar, duty roster and merit certificates
	for j in 2:
		var x=-3.36
		var y=1.66+j*.702
		box(x,y,4.84,.83,.569,.023,"9c3928")
		box(x,y,4.818,.785,.529,.024,"e4c68a")
		ink("奖   状",x,y+.117,4.797,.133,"9d3328",PI)
		ink("校运动会团体第二名" if j==0 else "优秀班集体",x,y-.066,4.796,.06,"51372a",PI)
		oval(x-.253,y-.159,4.795,.129,.129,.003,"a44332")
	for i in range(-3,4):
		for s in [-1,1]:
			box(3.858,2.76+i*.018,s*2.5,.052,.014,.132,"a19076")
	for i in range(9):
		var a=i*.233
		for j in [-1,1]:
			ink("＊",j*(.73+a),1.89+sin(i*3.2)*.45,4.787,.115,"a6bbad",PI)
	ink("十二月    12",3.72,2.04,4.78,.06,"883023",PI)
	box(3.63,1.92,4.803,.485,.644,.023,"e4dbc4")
	ink("12",3.63,1.91,4.781,.256,"b32c23",PI)
	ink("星期五",3.63,1.71,4.78,.065,"3d3b32",PI)
	decorate_hall()
	district()
	batch()
	atmosphere()

func plant(x,y,z):
	tube(Vector3(x,y,z),Vector3(x,y+.142,z),.169,"9c5534")
	tube(Vector3(x,y+.117,z),Vector3(x,y+.157,z),.192,"ab7043")
	tube(Vector3(x,y+.159,z),Vector3(x,y+.161,z),.17,"423426")
	for j in 27:
		var a=rand.randf_range(-PI,PI)
		var b=rand.randf_range(.13,1.47)
		var h=rand.randf_range(.115,.212)
		var tip=Vector3(sin(a)*sin(b),cos(b),cos(a)*sin(b))*h
		oval(x+tip.x,y+.15+tip.y,z+tip.z,.048,h*2.21,.015,pick(["486239","637740","7a8a42","4e683f"]),null,Vector3(b,a,0))

func mug(x,y,z):
	tube(Vector3(x,y,z),Vector3(x,y+.147,z),.122,"d9d5bd")
	tube(Vector3(x,y+.144,z),Vector3(x,y+.153,z),.129,"254b62")
	tube(Vector3(x,y+.153,z),Vector3(x,y+.155,z),.115,"54412b")
	for dy in [.033,.122]: box(x-.075,y+dy,z,.059,.012,.018,"c7c9ae")
	box(x-.102,y+.077,z,.013,.1,.018,"c7c9ae")
	ink("劳 动",x,y+.083,z+.063,.022,"ac4232")

func decorate_hall():
	for side in [-1,1]:
		box(5.42+side*1.21,.109,8,.08,.22,25.7,"363d32")
		box(5.42+side*1.12,3.46,8,.065,.077,25.66,"5c5849")
	for z in [-3.55,.38,4.71,8.18,12.50,16.02,20.37]:
		box(5.41,3.377,z,2.64,.327,.262,"bbb49f")
		box(6.592,1.762,z,.113,3.53,.276,"aea996")
		box(6.554,.655,z,.122,1.31,.312,"446352")
		box(4.136,1.76,z,.12,3.52,.268,"aeaa98")
		box(4.076,.656,z,.258,1.31,.29,"506853")
	for z in [2.54,7.83,12.5,17.87]:
		for i in 2:
			tube(Vector3(6.53,.08,z+i*.115),Vector3(6.53,3.42,z+i*.115),.062,"827c68")
			box(6.56,2.5,z+i*.115,.18,.067,.081,"4e524c")
	for z in [6.36,10.41,14.59,18.97]:
		box(6.633,2.892,z,.069,.704,1.79,"655d4b")
		for j in 7:
			for k in 7:
				box(6.57,2.625+.089*j,z-.705+k*.223+.057*(j%2),.073,.081,.207,pick(["754436","915b46","8f5347","ae6c4d"]))
		for s in [-1,1]:
			box(6.518,2.865,z+s*.841,.151,.72,.212,"aea997")
		box(6.51,2.535,z,.174,.082,1.897,"958c76")
	# Separate letters let the pressure of the brush vary along the wall.
	lettering("小远，过来一下。",9.94,1.987)
	lettering("我不说你。",14.18,1.81)
	lettering("就问你一句。",18.36,1.54)
	for i in 26:
		var a=Vector3(6.672,rand.randf_range(1.44,3.38),rand.randf_range(3.8,20.3))
		for j in rand.randi_range(4,15):
			var b=a+Vector3(0,-rand.randf_range(.013,.065),rand.randf_range(-.045,.045))
			tube(a,b,rand.randf_range(.002,.007),"605e54")
			a=b
	for z in [2.22,11.36]:
		box(5.43,2.947,z,.727,.269,.094,"2e4937")
		for s in [-1,1]:
			box(5.43+s*.248,3.29,z,.016,.551,.016,"55564c")
		ink("安 全 出 口",5.43,2.946,z-.053,.103,"a6ddac",PI)
		ink("安 全 出 口",5.43,2.946,z+.053,.103,"a6ddac")
	for z in [5,9,13,17]:
		var l=lamp(6.04,2.322,z+.45,.351,"ffdfb3",2.88)
		lamp_glass.append(l)
	# Bent conduits, quiet noticeboard and a cast-iron radiator
	for j in 27:
		box(6.47,.61,2.94+j*.062,.204,.72,.047,"837f6a")
	for y in [.321,.90]:
		box(6.51,y,3.72,.156,.058,1.73,"888470")
	box(6.595,1.98,3.69,.122,1.04,1.33,"563e2b")
	box(6.51,1.98,3.69,.052,.94,1.25,"30463a")
	for i in 3:
		box(6.467,1.901,3.29+.39*i,.013,.57,.334,pick(pages))
		for j in 7: box(6.452,1.74+.054*j,3.29+.39*i,.01,.008,.257,"83756a")
	ink("家 长 须 知",6.459,2.321,3.69,.117,"edd499",-PI/2)
	for z in [5.8,13.8]:
		for a in [-1,1]:
			box(4.138,1.268,z+a*.758,.11,2.56,.078,"513728")
			box(4.134,.684,z+a*.32,.059,.828,.526,"503225")
			box(4.122,1.823,z+a*.33,.018,.703,.018,"645141")
		box(4.145,2.56,z,.09,.096,1.62,"563627")
		box(4.149,1.821,z,.048,.82,.065,"524239")

func lettering(words,z,y):
	for j in words.length():
		var pos=z+(j-(words.length()-1)*.5)*.388
		var letter=ink(words[j],6.653,y+rand.randf_range(-.027,.027),pos,rand.randf_range(.36,.426),"a53820",-PI/2)
		letter.rotation.x=rand.randf_range(-.067,.067)
		letter.outline_size=1
		letter.outline_modulate=Color("95371e")
		for k in 46:
			var yy=y+rand.randf_range(-.176,.176)
			box(6.648,yy,pos+rand.randf_range(-.154,.151),.001,rand.randf_range(.002,.009),rand.randf_range(.003,.018),"a59581")

func district():
	for z in [-8,4]:
		tube(Vector3(-7.1,-5.91,z),Vector3(-7.1,5.77,z),.21,"736956")
		box(-7.1,4.84,z,2.55,.119,.112,"403e37")
	for j in 5:
		for k in 16:
			var x=-8.15+j*.453
			var z=-18+k*2.2
			tube(Vector3(x,4.86-j*.436-.6*cos(z*.32),z),Vector3(x,4.86-j*.436-.6*cos((z+2.2)*.32),z+2.2),.019,"37342d")
	for i in 2:
		var z=-6+i*13
		box(-19,-2.63,z,4.32,15.2,11.3,"96796a")
		for j in 5:
			for k in 4:
				var y=3.31-j*2.79
				var zz=z-4.105+k*2.66
				box(-16.799,y,zz,.16,1.82,1.738,pick(["4c5553","5c6261","57605b","856b4e"]))
				box(-16.654,y,zz,.12,1.85,.074,"b7b099")
				box(-16.654,y+.397,zz,.133,.076,1.83,"c2b8a2")
				box(-16.683,y-.94,zz,.48,.092,1.91,"b4ab98")
				if rand.randf()<.45:
					box(-16.517,y-.632,zz+1.12,.49,.55,.85,"aba793")
					box(-16.258,y-.635,zz+1.12,.026,.455,.52,"655f56")
					for a in 5: box(-16.233,y-.811+.084*a,zz+1.12,.035,.026,.496,"90897a")
		for j in 2: box(-16.615,-2.53,z-5.14+j*10.42,.139,15.2,.125,"c5bbaa")
	for i in [-1,1]:
		for k in 3:
			var x=30+i*(6+k*2)
			box(x,1.265,-7,.9,2.58,.91,"6b4a3a")
			box(x,2.605,-7,1.02,.12,1.05,"ebeff4")
			for j in 10: box(x,1.03+j*.098,-6.531,.721,.028,.015,"553c36")
		for j in 25:
			box(30+i*(4+j*.35),1.08,-7,.065,2.28,.067,"41434b")
		box(30+i*8.15,1.93,-7,8.71,.064,.065,"40404b")
	for i in 4:
		var y=2.6+i*2.11
		box(30,y,-14.16,33,.12,.15,"8e8578")
		for x in [18,24,30,36,42]: box(x,y,-14.158,.108,2.12,.15,"8b8174")
	box(30,1.6,-12.12,2.8,3.2,2.81,"746359")
	box(30,1.816,-10.67,2.47,1.182,.1,"cb9a59")
	for i in 5: box(29+i*.485,1.816,-10.59,.056,1.26,.062,"403e38")
	box(30,3.3,-12.12,3.48,.208,3.54,"e9e8db")
	lamp(30,2.9,-9.86,1.68,"ffb05f",5.1)
	ink("门 卫 室",30,2.75,-10.665,.205,"efe5b4")
	for j in 5:
		var z=-4.2+j*1.47
		for i in 2: oval(30.46+i*.282,.004,z+.58*i,.136,.009,.269,"979c9d",null,Vector3(0,.09 if i==0 else -.17,0))
	# Copper gutter above the bike rack
	box(27.78,2.36,2.419,4.014,.102,2.312,"565f63",null,Vector3(.14,0,0))
	box(27.78,2.431,2.419,4.028,.062,2.321,"f3eeea",null,Vector3(.14,0,0))
	for i in [-1,1]:
		box(27.78+i*1.812,1.17,2.617,.084,2.35,.084,"383c39")
		solid(27.78+i*1.812,1.17,2.617,.084,2.35,.084)

func atmosphere():
	glass=ShaderMaterial.new()
	glass.shader=preload("res://scripts/glass.gdshader")
	glass.set_shader_parameter("dust_map",grain_map)
	for i in 8:
		var pane=MeshInstance3D.new()
		add_child(pane)
		pane.mesh=QuadMesh.new()
		pane.mesh.size=Vector2(1.22,1.9)
		pane.material_override=glass
		pane.rotation.y=PI/2
		pane.position=Vector3(-4.006,2.104,-4.375+i*1.25)
		pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		panes.append(pane)
	specks=CPUParticles3D.new()
	add_child(specks)
	specks.position=Vector3(-2.45,1.7,0)
	specks.amount=360
	specks.lifetime=13.
	specks.preprocess=8.
	specks.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	specks.emission_box_extents=Vector3(1.75,1.238,4.76)
	specks.gravity=Vector3(.003,.003,.002)
	specks.direction=Vector3(.55,.66,0)
	specks.spread=85.
	specks.initial_velocity_min=.016
	specks.initial_velocity_max=.047
	specks.mesh=QuadMesh.new()
	specks.mesh.size=Vector2(.006,.006)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color=Color(1,.88,.59,.36)
	specks.mesh.material=m
	specks.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
