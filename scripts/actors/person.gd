extends Node3D
# Local forward +Z. A small articulated paper-doll rig with a shared seated pose.
var head
var eyes
var chest
var mouth
var arm
var is_dad := false
var seated := true
var legs
var standing
var joints=[]
var speaking := false
var feeling := 0.
var following := true
var age := 0.0
var glance := 0.0
var lift := 0.0
var scarf

func make(r,dad=false):
	is_dad = dad
	var cloth = "28323b" if dad else "254170"
	var skin = "cb8764" if dad else "f4b795"
	var hair = "211e21" if dad else "302632"
	var red = "96312a"
	chest = r.pivot(Vector3.ZERO,self)
	chest.position.y = .54
	head = r.pivot(Vector3(0,.618,.043),chest)
	eyes = r.pivot(Vector3(0,-.003,.0),head)
	r.oval(0,0,0,.40,.24,.30,cloth,chest)
	r.oval(0,.244,0,.432,.595,.301,cloth,chest)
	r.oval(0,.443,0,.478,.23,.314,cloth,chest)
	r.oval(0,.51,0,.152,.22,.153,skin,chest)
	r.tube(Vector3(0,.03,.143),Vector3(0,.48,.148),.013,"ded1ba",chest)
	legs=r.pivot(Vector3.ZERO,chest)
	standing=r.pivot(Vector3.ZERO,chest)
	standing.hide()
	for i in [-1,1]:
		r.tube(Vector3(i*.104,0,0),Vector3(i*.119,-.884,0),.184,cloth,standing)
		r.oval(i*.119,-.875,.048,.193,.16,.336,"251f23" if dad else "ddd9cb",standing)
		var hip = Vector3(i*.109,-.013,.015)
		var knee = Vector3(i*.124,-.046,.398)
		var heel = Vector3(i*.118,-.45,.324)
		r.tube(hip,knee,.159,cloth,legs)
		r.oval(knee.x,knee.y,knee.z,.16,.163,.166,cloth,legs)
		r.tube(knee,heel,.136,cloth,legs)
		r.oval(heel.x,-.45,.396,.136,.155,.272,"201c24" if dad else "d6ccb7",legs)
		r.oval(heel.x,-.502,.396,.14,.043,.275,"403537",legs)
		if not dad:
			r.tube(hip+Vector3(.072*i,.008,0),knee+Vector3(.074*i,0,0),.024,"e8dfcc",legs)
		var joint = r.pivot(Vector3(.204*i,.419,0),chest)
		joints.append(joint)
		if i==1: arm=joint
		var elbow = Vector3(.044*i,-.215,.155)
		var wrist = Vector3(-.085*i,-.105,.435)
		r.oval(0,0,0,.16,.163,.158,cloth,joint)
		r.tube(Vector3.ZERO,elbow,.15,cloth,joint)
		r.oval(elbow.x,elbow.y,elbow.z,.153,.15,.15,cloth,joint)
		r.tube(elbow,wrist,.123,cloth,joint)
		r.oval(wrist.x,wrist.y,wrist.z+.046,.094,.065,.162,skin,joint)
		r.oval(wrist.x-i*.041,wrist.y+.008,wrist.z+.037,.046,.04,.08,skin,joint)
		if not dad:
			r.tube(Vector3(.066*i,.022,0),elbow+Vector3(.068*i,0,0),.036,"fff6d9",joint)
			r.tube(elbow+Vector3(.061*i,.016,0),wrist+Vector3(.05*i,.015,0),.027,"e9eadb",joint)
			r.tube(Vector3(.036*i,.36,.13),Vector3(.199*i,.39,.065),.054,"f9edd9",chest)
		else:
			for j in 4: r.oval(0,j*.102+.065,0,.447,.182,.308,cloth,chest)
			r.oval(.145*i,.006,0,.042,.076,.053,skin,head)
		r.oval(i*.054,0,.119,.042,.016,.017,"35202a",eyes,Vector3(0,i*.3,.055*i))
		r.oval(i*.054,-.009,.121,.027,.038,.018,"342125",eyes)
		r.oval(i*.049,.0001,.13,.007,.007,.006,"ffeed7",eyes)
		r.oval(i*.058,.034,.118,.065,.011,.012,hair,head,Vector3(0,i*.4,-.1*i))
		r.oval(i*.079,-.036,.102,.048,.018,.011,"c47c5b" if dad else "eb8d77",head,Vector3(0,.65*i,0))
	r.oval(0,.014,-.008,.298,.359,.301,skin,head)
	r.oval(0,-.047,.014,.24,.235,.234,skin,head)
	r.oval(0,-.039,.135,.028,.032,.029,skin,head)
	mouth = r.pivot(Vector3(0,-.081,.119),head)
	r.oval(0,0,0,.046,.007,.008,"793f39",mouth)
	if dad:
		r.oval(0,.135,-.035,.317,.175,.312,hair,head)
		r.oval(0,.068,-.09,.319,.235,.209,hair,head)
		for i in [-1,1]:
			r.oval(.137*i,.065,-.028,.049,.138,.177,hair,head)
			r.oval(.147*i,.071,.003,.032,.077,.091,"5a5250",head)
			r.tube(Vector3(.134*i,.45,.085),Vector3(.188*i,.581,.018),.079,"444143",chest)
		r.oval(0,.481,-.055,.47,.194,.343,"3c4042",chest)
		head.scale = Vector3(.874,.971,.876)
		chest.scale = Vector3(1.08,1.04,1.02)
	else:
		head.scale = Vector3(.864,.934,.862)
		r.oval(0,.089,-.046,.352,.309,.351,hair,head)
		r.oval(0,.0,-.107,.354,.342,.231,hair,head)
		for i in [-1,1]:
			r.oval(i*.145,-.004,.013,.069,.35,.179,hair,head,Vector3(.09,0,.065*i))
			r.oval(i*.119,.061,.087,.058,.271,.091,hair,head,Vector3(.23,0,.18*i))
			r.oval(i*.111,.122,.055,.066,.031,.105,"50323b",head,Vector3(0,i*.51,.04))
		for j in 8:
			var x = (j-3.5)*.028
			r.oval(x,.113,.104-x*x*2,.055,.155+.017*sin(j*2),.09,hair,head,Vector3(-.38,0,.31))
		r.oval(0,.039,-.221,.142,.107,.09,red,head)
		r.oval(0,-.139,-.232,.156,.393,.135,hair,head,Vector3(.17,0,0))
		r.oval(.132,.037,.095,.011,.019,.085,"e6b854",head,Vector3(0,-.63,.26))
		scarf=r.pivot(Vector3(0,.484,0),chest)
		r.oval(0,.008,0,.428,.146,.366,red,scarf,Vector3(0,0,-.11))
		r.oval(0,-.018,.041,.38,.128,.316,"c34531",scarf,Vector3(0,0,.22))
		r.box(.105,-.16,.165,.112,.312,.057,red,scarf,Vector3(-.08,0,.13))
		for j in 3: r.box(.12,-.26+j*.022,.192,.113,.009,.013,"eea069",scarf,Vector3(0,0,.13))
		r.box(-.117,.298,.132,.098,.047,.028,"e9dfcb",chest,Vector3(0,-.4,0))
		r.box(-.117,.301,.147,.069,.009,.008,"b43837",chest,Vector3(0,-.4,0))

func stand(on):
	seated=not on
	standing.visible=on
	legs.visible=not on
	for j in joints: j.rotation.x=.99 if on else 0.
	chest.position.y=.54 if seated else 1.

func _process(dt):
	if not is_visible_in_tree(): return
	age += dt
	chest.position.y = (.54 if seated else 1.)+sin(age*2.6)*.005
	eyes.scale.y = .075 if fmod(age,3.7)<.14 else 1.0
	mouth.scale.y = 1.0+(abs(sin(age*13))*3.3 if speaking else 0.0)
	var tilt = .24 if is_dad else .14
	var turn = 0.0
	if following:
		var target = to_local(get_viewport().get_camera_3d().global_position)
		turn = clampf(atan2(target.x,maxf(.18,target.z)),-1.28,1.28)
		tilt = clampf(-atan2(target.y-(1.2 if seated else 1.65),Vector2(target.x,target.z).length()),-.32,.38)
	if not is_dad and following:
		var down=smoothstep(.73,1.,sin(age*.94)) if not speaking else 0.
		glance=lerpf(glance,down,1.-exp(-dt*5.))
		turn=lerpf(turn,.09,glance)
		tilt=lerpf(tilt,.43,glance)
	head.rotation.y = lerp_angle(head.rotation.y,turn,1-exp(-dt*4))
	head.rotation.x = lerp_angle(head.rotation.x,tilt+.039*sin(age*2.71),1-exp(-dt*5))
	head.rotation.z = .033*sin(age*1.43) if not is_dad else 0
	arm.rotation.x = (0. if seated else .99)-.032*sin(age*3.3)-lift
