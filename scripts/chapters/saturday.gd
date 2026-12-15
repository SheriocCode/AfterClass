extends RefCounted
# The view, drawing, and ride are in the game world. No cutaway illustration.
const BASE=220.
const TARGETS={
	"palace":[Vector3(216.84,1.62,-25.38),"读招生栏","后街口画室门口，左边绿框里夹着招生简章",2.4],
	"paper":[Vector3(224.85,1.27,-30.51),"接过半张报纸","进门往右，值班室的柜台上压着一摞报纸",2.34],
	"study":[Vector3(220,1.371,-32.465),"坐到画架前","画室中间的那张纸还是空的",2.21],
	"racks":[Vector3(223.12,.92,-25.11),"把车推出来","出门去车棚，绿自行车靠在门外的铁架上",2.42],
	"downhill":[Vector3(220,1.,-20),"","W 踩车   A D 转把   S 刹车   空格 响铃   E 自动骑行",0.],
	"uphill":[Vector3(220,3.,24),"","W 踩车   A D 转把   S 刹车   空格 响铃   E 自动骑行",0.]
}
const ORDER={"ride":"downhill","palace":"paper","paper":"study","study":"racks","racks":"uphill"}
const LINES={
	"ride":["赵小满|你爸那辆绿色的？","周远|嗯。后座的弹簧别碰，夹手。","赵小满|我妈让我问完学费就回。",
	"赵小满|要是老师问我想学多久，你就说你在外边等。","周远|你想学多久？","赵小满|一直学。",
	"周远|坐稳了。到坡底喊我一声，刹车有点松。","!downhill_day"],
	"arrived":["!palace_day","赵小满|哎，都到门口了。","周远|让你喊我呢。","赵小满|刚才那片叶子，一直跟着咱俩。","赵小满|你看，那儿有张新的招生简章。"],
	"palace":["招生简章|素描基础班。每周六上午九点。可试听一次。","周远|你看最底下一行。","赵小满|家长签字……",
	"周远|再往下一行。","赵小满|试听免签。","赵小满|周远，咱俩先进屋暖和一会儿吧。","!enter_lesson_day"],
	"paper":["值班员|找谁啊？","周远|陪同学来的。我在这儿等她。","值班员|给。垫着坐，椅子刚刷的漆。",
	"周远|大爷把报纸撕成两半。咱学校秋运会的照片，王杰跨栏，腿撕下来一条。",
	"赵小满|周远！","周远|我在这儿呢。","赵小满|老师说还富余一张纸。你进来吧。","赵小满|把王杰那条腿也给我吧，我这儿凳子也没干。"],
	"study":["!at_board","美术老师|把眼前最想带回去的东西画下来。别打格子啊。","周远|这张纸又没写名字，待会儿怎么知道哪张是谁的？",
	"赵小满|画成你那样的，肯定是你的。","周远|我还没动笔呢。","赵小满|嗯。那你看着点儿，我可只站五分钟。",
	["你拿好画夹，我试试。","我还是画我爸那辆车吧。","pose","spokes"]],
	"pose":["!pose","赵小满|等一下。画夹往上拿点。","周远|干吗？","赵小满|把校徽挡住，省得老师给我打电话。","!draw","!after_drawing"],
	"spokes":["!spokes","赵小满|后座留长一点。","周远|你是有多占地方。","赵小满|我替画夹要的。","!draw","!after_drawing"],
	"shown":["!show_study","周远|我把纸往她那边推了推。",
	"赵小满|等会儿，先别写名字。","周远|她在纸角上画了两道竖杠，一长一短。","!sign_study","赵小满|喏，这是咱俩的签名。",
	"周远|短的那个是你？","赵小满|长的是我。你骑车坐着呢。",
	"美术老师|想来上课的，十二月十六号带三张日常速写来。画身边的人就行。",
	"赵小满|周远，这张借我两天。我给你压平了再还。","!back_foyer_day","赵小满|走吧，我请你吃烤冷面。咱俩钱凑一起够一份。"],
	"racks":["周远|我说我的车怎么这么干净。","赵小满|大爷拿擦玻璃的布，把后座擦了三遍。",
	"值班员|姑娘，你坐好啊。这段上坡老长了。","赵小满|您进去吧！","!uphill_day"],
	"hungry":["!later","!bell_reply","周远|你把画夹从我背上拿下来行吗？","赵小满|我没拿画夹顶着你啊。",
	"周远|哦。","赵小满|……凉了就不好吃了。咱俩去买吧。"]
}
var campus:Node3D
var cycle:Node3D
var parked:Node3D
var sunlight:DirectionalLight3D
var road_lights=[]
var sketch=preload("res://scripts/play/charcoal.gd").new()
var crank
var mounted=false
var auto_ride=false
var back=false
var offset=0.
var pace=0.
var heading=0.
var wheel=0.
var yaw=0.
var pitch=-.276
var travelled=0.
var bells=0
var last_bell=-9.
var elapsed=0.
var speech_index=0
var poles=[]
var to_shop=false
var turn=-1.
var turn_x=0.

func build(g):
	if campus: return
	var w=g.room
	campus=w.load_set("Saturday06")
	campus.name="Saturday"
	g.add_child(campus)
	campus.position.x=BASE
	campus.process_mode=Node.PROCESS_MODE_PAUSABLE
	cycle=campus.find_child("Cycle",true,false)
	parked=g.term.blocks.Bicycle.duplicate()
	campus.add_child(parked)
	parked.position=Vector3(3.505,0,-23.63)
	sunlight=w.sun.duplicate()
	campus.add_child(sunlight)
	sunlight.directional_shadow_max_distance=37.
	sunlight.shadow_bias=.042
	sunlight.light_angular_distance=.86
	sunlight.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	var sign_names=[
	["向 阳 照 相 馆","修 鞋  配 钥 匙","油 糕   豆 腐","教 辅 书 店","寻 呼 台","巧 云 理 发","后 街 音 像","五 金 电 料","大众自行车修理","电 影 院"],
	["老书店后巷","梁 记 馄 饨","春 雨 文 具","清 风 洗 衣 店","美 发 厅","打 字   复 印","早 市 豆 腐 脑","同 仁 药 房","丸 子 汤","清 河 眼 镜"]]
	for side in [-1,1]:
		for j in 10:
			var z=-21.+j*6.
			var base=road_level(z)
			if side==-1 and j==6:
				w.ink("后  街  音  像",side*21.541,base+3.731,z,.435,"f3dea3",PI/2,0,campus).font=g.ui.press.sign
				w.ink("后 街 口    音 像 门 市",side*7.27,base+3.02,z,.333,"f4dfb1",PI/2,0,campus).font=g.ui.press.hand
				for s in [-1,1]:
					w.ink("磁 带\n代 录",-6.276,base+3.448,z-2.369+s*.078,.286,"ffebbe",0 if s==1 else PI,0,campus)
					w.ink("西  巷" if s==1 else "23 号",-7.319,base+2.521,z-2.599*s,.142,"fff8cd",PI/2,0,campus)
				continue
			w.ink(sign_names[0 if side<0 else 1][j],side*7.368,base+2.946,z,.365,"f9ebc4",-side*PI/2,0,campus)
			if (side==1 and j==4) or (side==-1 and j==5):
				var pole=campus.find_child("FrontPole" if side==1 else "OldPole",true,false)
				pole.material_override=ShaderMaterial.new()
				pole.material_override.shader=preload("res://shaders/barber.gdshader")
				pole.material_override.set_shader_parameter("faded",side<0)
				poles.append(pole.material_override)
				for s in [-1,1]:
					w.ink("美 发" if side==1 else "理 发",side*6.90,base+3.687,z+side*2.02+s*.092,.357,"fff3d2",0 if s==1 else PI,0,campus)
				w.ink("洗 剪\n三 元" if side==1 else "剪 发\n两 元",side*6.072,base+.64,z-side*1.226,.173,"f6edce",-side*PI/2,-.132,campus).font=g.ui.press.hand
			elif j%4==1 or j==6:
				w.ink("热   饮",side*6.428,base+.705,z-side*1.609,.179,"fee9bb",-side*PI/2,0,campus)
			if (side==1 and j in [1,6,8]) or (side<0 and j==2):
				w.ink({1:"馄  饨",2:"油  糕",6:"豆 腐 脑",8:"丸 子 汤"}[j],side*6.076,base+.717,z+side*1.438,.212,"672f27",-side*PI/2,0,campus).font=g.ui.press.sign
	for i in 5:
		var x=(i-2)*1.273
		w.ink("后街口画室"[i],x+.038,5.231,-26.452,.984,"111d1d",0,0,campus).font=g.ui.press.hand
		w.ink("后街口画室"[i],x,5.282,-26.398,.984,"f8dba2",0,0,campus).font=g.ui.press.hand
	w.ink("素 描   /   速 写", -5.911,5.323,-26.395,.322,"e1cba2",0,0,campus).font=g.ui.press.sign
	w.ink("色 彩   /   集 训",5.911,5.323,-26.395,.322,"e1cba2",0,0,campus).font=g.ui.press.sign
	w.ink("后 街 口\n1 3 7", -2.045,2.39,-26.293,.092,"faf5e6",0,0,campus)
	w.ink("进 门 须 知",2.06,1.874,-26.291,.052,"fff8dd",0,0,campus)
	w.ink("画架用完\n请放回原处\n炭条自备",2.06,1.624,-26.308,.044,"59463b",0,0,campus)
	w.ink("周 六\n素描课\n\n可试听",3.15,1.063,-26.046,.144,"9a4231",0,-.125,campus).font=g.ui.press.hand
	w.ink("招 生 简 章",-3.162,1.951,-25.38,.151,"fff0d8",0,0,campus)
	w.ink("素描基础班     周六  9:00\n试  听       免 收 费 用\n报名请携带家长签字回执",-3.162,1.568,-25.38,.086,"3a493e",0,0,campus)
	w.ink("＊  试 听 免 签",-3.004,1.239,-25.375,.091,"a13823",0,0,campus).rotation.z=.047
	w.ink("今 天 有 课",0,3.466,-26.655,.252,"34251f",0,0,campus).font=g.ui.press.sign
	w.ink("值   班   室",5.361,3.256,-30.944,.323,"f7ebd6",0,0,campus)
	w.ink("静 物 练 习",-1.086,2.431,-38.101,.329,"f4eccc",0,0,campus)
	w.ink("先看形，再看光。     11 月 11 日",-1.086,1.831,-38.102,.153,"e6d9a7",0,0,campus)
	for light in [[-3.54,2.94,-31.43,.88,"ffeed2",7.4],[.64,3.4,-32.391,.96,"ffe4b5",6.6],[4.876,3.36,-28.978,1.34,"ffeabd",5.2],[-2.74,3.641,-24.63,.65,"ffe4c1",5.4]]:
		road_lights.append(w.lamp(light[0],light[1],light[2],light[3],light[4],light[5],campus))
	# The bike path has a continuous slope. Walking is on the level forecourt and studio.
	for x in [-1,1]:
		bound(w,x*5.832,-26.873,8.97,.527)
		bound(w,x*1.471,-26.21,.174,1.53)
		bound(w,x*7.781,-32.682,.232,11.673)
		bound(w,x*6.104,-21.744,.381,10.543)
		bound(w,x*3.89,-24.037,1.315,1.174)
	for line in [[0,-17.4,15,.297],[0,-38.234,16,.434],[-.93,-36.807,3.1,1.03],
		[5.389,-30.732,4.943,1.141],[-3.162,-25.5,1.542,.32],[3.076,-25.306,2.741,.925],
		[-7.326,-34.135,.61,4.57],[7.326,-34.135,.61,4.57],
		[-4.,-30.4,1.227,1.661],[-5.721,-32.33,1.161,1.597],[-3.44,-33.313,1.094,1.517],
		[-2.166,-34.714,1.11,1.737],[1.26,-34.811,1.141,1.71],[3.346,-32.962,1.12,1.53],
		[5.335,-34.551,1.4,1.781],[0,-32.634,.861,.815]]:
		bound(w,line[0],line[1],line[2],line[3])
	sketch.build(campus)
	crank=g.snd.loop("chain",-80)
	print("SATURDAY_OK")
func bound(w,x,z,width,depth):
	w.solid(BASE+x,.941,z,width,1.9,depth)
func road_level(z): return clampf((z+17.)*.052,0.,2.34)
func enter(g,id):
	build(g)
	g.term.street.hide()
	g.room.hide()
	g.dad.hide()
	g.girl.carry(true)
	g.girl.following=true
	campus.show()
	g.late=true
	var warm=id in ["back_foyer_day","uphill_day"]
	mounted=id in ["downhill_day","uphill_day"]
	parked.visible=not mounted
	cycle.visible=mounted
	g.girl.visible=not mounted
	g.room.env.ambient_light_color=Color("ded8c4" if warm else "ced7d0")
	g.room.env.ambient_light_energy=.393 if mounted else .453
	g.room.env.background_color=Color("cfb59a" if warm else "ccd2c8")
	g.room.env.fog_light_color=Color("cba078" if warm else "cec3aa")
	g.room.env.fog_density=.0081 if mounted else .0089
	g.room.enamel.set_shader_parameter("breeze",.77)
	sunlight.look_at(sunlight.global_position+(Vector3(-.384,-.617,1.) if warm else Vector3(.458,-1.,-.791)),Vector3.UP)
	sunlight.light_color=Color("ffd396" if warm else "fff1ce")
	sunlight.light_energy=(.544 if warm else .587) if mounted else (.653 if warm else .694)
	g.snd.air.volume_db=-13 if mounted else (-31 if id=="enter_lesson_day" else -20)
	g.snd.hum.volume_db=-61 if mounted else -39
	g.ui.date_time=0.
	g.ui.pedal_text=""
	g.ui.bike_speaker=""
	if mounted:
		start(g,id=="uphill_day")
		return
	g.eye.rotation.z=0.
	g.eye.position.x=0.
	g.focusing=false
	match id:
		"palace_day":
			g.ui.date_card="星期六    ·    画室"
			g.ui.date_time=3.2
			g.girl.position=Vector3(218.13,0,-24.372)
			g.girl.rotation.y=-.73
			g.place(Vector3(220.33,0,-20.021),Vector3(217.771,1.864,-25.386))
			g.snd.fx("key",-16,.77)
		"enter_lesson_day":
			g.girl.position=Vector3(219.215,0,-32.708)
			g.girl.rotation.y=.467
			g.place(Vector3(217.617,0,-23.407),Vector3(220.8,1.638,-27.8))
			g.snd.fx("door",-14,1.38)
		"back_foyer_day":
			g.girl.position=Vector3(222.102,0,-24.93)
			g.girl.rotation.y=2.87
			g.place(Vector3(219.421,0,-31.282),Vector3(220.342,1.553,-26.283))
			g.snd.fx("chair",-17)
	g.girl.stand(true)

func exit_road(g):
	mounted=false
	g.ui.pedal_text=""
	g.ui.bike_speaker=""
	g.ui.riding=false
	g.eye.rotation.z=0.
	g.eye.position.x=0.
	g.focusing=false
	if crank: crank.volume_db=-80
	if campus: campus.hide()

func event(g,cmd):
	match cmd:
		"pose": g.read["drawing_pose"]=true
		"spokes": g.read.erase("drawing_pose")
		"at_board":
			g.hold_view(Vector3(219.648,0,-31.342),Vector3(219.72,1.402,-32.479),45.)
			g.snd.fx("chair",-15)
		"draw":
			sketch.begin(g)
			return true
		"after_drawing":
			g.play_lines("shown")
			return true
		"show_study":
			g.snd.fx("paper",-12)
			if g.read.has("drawing_pose"):
				g.timeline.push_front("赵小满|我发卡是别在这一边的。算了，你看我，跟我照镜子是反的。")
			else:
				g.timeline.push_front("赵小满|车后座上两道杠。以后我跟画夹一人坐一边。")
		"sign_study": sketch.sign_page(g)
		"bell_reply":
			if g.read.has("bell_twice"):
				g.timeline.push_front("周远|我到现在一听见两声车铃，脚就会停一下。")
				g.timeline.push_front("赵小满|我敲桌子两下，你就按两下铃。我在楼上也听得到。")
		_: return false
	return false

func start(g,returning):
	back=returning
	to_shop=false
	turn=-1.
	auto_ride=false
	offset=1.12
	heading=0.
	wheel=0.
	pace=0.
	pitch=-.266
	yaw=0.
	travelled=0.
	bells=0
	elapsed=0.
	last_bell=-9.
	speech_index=0
	g.ui.riding=true
	g.ui.pedal_text=""
	g.ui.bike_speaker=""
	g.ui.bike_tip=TARGETS["downhill"][2]
	g.ui.bike_help=6.5
	g.ui.bike_talk=0.
	g.player.velocity=Vector3.ZERO
	g.eye.fov=68.
	g.eye.rotation.z=0.
	g.snd.fx("tin",-18,.84)
	position_rider(g,0.)

func controls(g,ev,key,click):
	if ev is InputEventMouseMotion:
		yaw=clampf(yaw-ev.relative.x*g.sens*.0022,-1.5,1.5)
		pitch=clampf(pitch-ev.relative.y*g.sens*.002,-.96,.82)
	if key==KEY_F and back and travelled<30.6:
		to_shop=not to_shop
		g.ui.bike_help=3.4
		g.ui.bike_tip="过理发店往右拐     F   还是直走" if to_shop else "直走去买烤冷面     F   拐进后街"
		g.snd.fx("tick",-18)
	elif key==KEY_H:
		g.ui.bike_tip=TARGETS["downhill"][2]
		g.ui.bike_help=6.
	elif key in [KEY_E,KEY_ENTER]:
		auto_ride=not auto_ride
		g.ui.bike_tip="自动骑行    鼠标环顾    空格响铃    S 刹车" if auto_ride else TARGETS["downhill"][2]
		g.ui.bike_help=3.8
	elif key==KEY_S:
		auto_ride=false
	elif (click or key==KEY_SPACE) and elapsed-last_bell>.138:
		g.snd.fx("ring",-9,1.058 if bells%2==0 else .974)
		if elapsed-last_bell<1.35 and not g.read.has("bell_twice"):
			g.read["bell_twice"]=true
			line(g,"赵小满","嗯，听见了。两下是让我等你，对吧？")
		bells+=1
		last_bell=elapsed

func line(g,who,words):
	g.ui.bike_speaker=who
	g.ui.pedal_text=words
	g.ui.bike_talk=3.04
	g.ui.remember(who,words)

const DOWN=[[3.4,"赵小满","周远，你校服后面有两个小洞。"],[17.8,"周远","别抠！是我妈拿烟头烫的，怕跟别人穿混了。"],[33.2,"赵小满","那我记住啦。"]]
const UP=[[2.58,"赵小满","要不我下来吧？"],[15.7,"周远","等会儿。过了理发店就下。"],[30.1,"赵小满","这都过了两个理发店了。"]]
func pedal(g,dt):
	elapsed+=dt
	var brake=Input.is_physical_key_pressed(KEY_S)
	var pedal_down=(Input.is_physical_key_pressed(KEY_W) or auto_ride) and not brake
	var rotate=float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A))
	var limit=3.58 if back else 4.283
	var remaining=(43. if to_shop else 45.)-travelled
	var desired=minf(limit,1.113+remaining*.72) if pedal_down else 0.
	var accel=(2.1 if back else 2.49) if pedal_down else (1.54 if back else .68)
	pace=move_toward(pace,desired,dt*(7.1 if brake else accel))
	if to_shop and travelled>=23.:rotate=clampf((1.12-offset)*1.21,-1.,1.)
	elif auto_ride and rotate==0.: rotate=clampf((1.12-offset)*.4,-.48,.48)
	wheel=lerpf(wheel,rotate,1.-exp(-dt*6.3))
	heading=lerpf(heading,wheel*.38,1.-exp(-dt*4.6))
	offset=clampf(offset+sin(heading)*pace*dt,-3.243,3.243)
	if absf(offset)>3.24: heading=lerpf(heading,0.,.24)
	if turn<0.:
		travelled=minf(45.,travelled+maxf(.78,cos(heading))*pace*dt)
		if to_shop and travelled>=30.6:
			turn=0.
			turn_x=clampf(-offset,-3.243,3.243)
			g.ui.bike_help=0.
	g.ui.bike_help-=dt
	g.ui.bike_talk-=dt
	if pace<.09 and g.ui.bike_help<.33:
		g.ui.bike_help=1.1
		g.ui.bike_tip=TARGETS["downhill"][2]
	if back and travelled>14. and travelled<30.6 and pace>.38:
		g.ui.bike_help=.29
		g.ui.bike_tip="过理发店往右拐      F   还是直走" if to_shop else "直走去冷面摊      F   拐进后街听歌"
	for j in poles.size():poles[j].set_shader_parameter("advance",fmod(elapsed*(.393 if j==0 else -.215),1.))
	var timed=UP if back else DOWN
	if speech_index<timed.size() and travelled>timed[speech_index][0] and g.ui.bike_talk<.1:
		var item=timed[speech_index]
		line(g,item[1],item[2])
		speech_index+=1
	crank.pitch_scale=.73+.112*pace
	crank.volume_db=lerpf(-52.,-19.,smoothstep(.0,1.366,pace))
	g.snd.air.volume_db=-24.+pace*2.52
	if turn>=0.:
		take_lane(g,dt)
		return
	position_rider(g,dt)
	if travelled>=45.:
		mounted=false
		g.ui.riding=false
		crank.volume_db=-80.
		g.snd.fx("brake",-16,.86)
		g.pending="snack" if back else "palace"
		g.play_lines("hungry" if back else "arrived")

func take_lane(g,dt):
	# A right turn around the low curb. There is time to look back or to brake.
	turn+=dt*minf(pace,2.98)
	var t=clampf(turn/7.6,0.,1.)
	var a=Vector2(turn_x,10.6)
	var b=Vector2(turn_x,13.842)
	var c=Vector2(-3.778,15.)
	var d=Vector2(-6.721,15.)
	var at=a.bezier_interpolate(b,c,d,t)
	at.x-=maxf(0.,turn-7.6)
	var facing=a.bezier_derivative(b,c,d,t).normalized()
	var compass=atan2(-facing.x,-facing.y)
	var lift=smoothstep(3.88,4.2,-at.x)*.094+smoothstep(6.45,7.56,-at.x)*.086
	var height=road_level(at.y)+lift
	var dir=Vector3(facing.x,.052*facing.y,facing.y)
	g.player.position=Vector3(BASE+at.x,height,at.y)
	g.player.rotation.y=compass
	g.eye.rotation.y=yaw
	g.eye.rotation.x=lerpf(pitch,-.116,smoothstep(0.,4.,turn))
	g.eye.rotation.z=sin(t*PI)*.057*minf(1.,pace*.42) if g.bob else 0.
	g.eye.position.y=1.478+(.013*sin(turn*5.1) if g.bob else 0.)
	cycle.position=Vector3(at.x,height,at.y)+dir*.622
	cycle.rotation=Vector3(.052*facing.y,compass-.102*sin(t*PI),g.eye.rotation.z)
	travelled=30.6+turn
	if turn>=12.38:
		mounted=false
		g.ui.riding=false
		crank.volume_db=-80
		g.snd.fx("brake",-18,.939)
		g.pending="dub"
		g.play_lines("turn_in")

func position_rider(g,dt):
	var z=-20.+travelled if back else 25.-travelled
	var x=-offset if back else offset
	var h=road_level(z)
	var rot=(PI if back else 0.)-heading
	var slope=(.052 if back else -.052) if z> -17. else 0.
	var bob=minf(1.,pace*.46) if g.bob else 0.
	var pedal_wobble=bob*sin(travelled*1.863)*(.021 if back else .012)
	g.player.position=Vector3(BASE+x,h,z)
	g.player.rotation.y=rot
	g.eye.rotation.y=yaw
	g.eye.rotation.x=pitch+slope*.68
	g.eye.rotation.z=lerpf(g.eye.rotation.z,bob*(-wheel*.049+pedal_wobble*.47),1.-exp(-dt*6.))
	g.eye.position.y=1.478+(.004*sin(travelled*10.1)+.009*sin(travelled*3.726))*bob
	g.eye.position.x=pedal_wobble
	g.eye.fov=lerpf(g.eye.fov,68.+pace*.64,1.-exp(-dt*3.))
	cycle.position=Vector3(x,h,z)+Basis(Vector3.UP,rot)*Vector3(0,slope*.622,-.622)
	cycle.rotation=Vector3(slope,rot-wheel*.234,-wheel*.065+pedal_wobble)
