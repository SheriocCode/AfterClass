extends RefCounted
# The boy slept through every early batch. Here it is the girl who remembers.
# The clock and the child's bicycle seat both lead back to the same shop.
const Land=preload("res://scripts/world/bean_house.gd")
const Call=preload("res://scripts/audio/leaf_call.gd")
const P=Land.P
const TOWN=preload("res://scripts/world/town_lane.gd").P
const ALARM=Vector3(-8.248,.919,-5.145)
const TARGETS={
	"town_alarm":[TOWN+ALARM,"听那只红闹钟   ·   小满的清晨","",2.286],
	"beanmorning":[P+Land.BIKE,"推车去接妈妈   ·   回到白天","门口那辆，后座垫着红毯子。",2.271],
	"bean_sandal":[P+Vector3(-1.89,.067,-8.717),"找床底下的小凉鞋","",1.862],
	"bean_lesson":[P+Vector3(-1.337,.831,-9.887),"翻开暑假作业","",1.966],
	"bean_calendar":[P+Vector3(-2.806,1.526,-10.228),"看墙上谁过生日","",2.613],
	"bean_towel":[P+Vector3(1.841,1.473,-9.878),"踮脚读毛巾上的字","",2.198],
	"bean_lid":[P+Vector3(3.349,.967,-7.422),"掀开黑缸上的盖","",2.08],
	"bean_cloth":[P+Vector3(3.172,.943,-8.445),"看光面儿和花面儿","",2.26],
	"bean_watch":[P+Land.CLOCK,"听小红钟的动静","",2.119],
	"bean_rock":[P+Vector3(2.48,1.371,-5.48),"看木板往下沉","",2.257],
	"bean_heat":[P+Vector3(-2.757,1.047,-5.116),"看师傅点豆腐","",2.52],
	"bean_drip":[P+Land.TABLE,"仰头看布兜","",2.421],
	"bean_pouch":[P+Vector3(3.267,.619,-1.493),"翻翻绿色书包","",1.986],
	"bean_basin":[P+Land.BASIN,"拿竹筷挑豆皮","",2.154],
	"bean_songbook":[P+Land.HOLE,"叼片叶子吹口哨","",1.942],
	"bean_tape":[P+Vector3(-2.609,1.258,-.014),"从窗户破的地方往外看","",1.911],
	"bean_box":[P+Vector3(2.759,1.194,.862),"看王姨分筐","",2.237],
	"bean_stem":[P+Vector3(-5.128,.893,4.539),"摸树上钉着的车条","",2.396]}
const LINES={
	"town_alarm":["!bean_close","远然|那根红的，指着四点半。","陈小满|当啷一响，全街就他一个人醒。","远然|我打小就想看他点一回豆腐。定了十年闹钟，没起来过。","陈小满|我起来过。你往这边靠。","远然|她把手心拢在我耳朵上。","!bean_open","!bean_day","王姨|小满，跟你妈换班去。","陈小满|那年我八岁，睡在豆腐坊里屋。睁开眼，先找我妈的毛巾。"],
	"bean_sandal":["陈小满|左脚这只让耗子拖跑过一回。","王姨|耗子还给你洗干净了？","陈小满|我妈趁我睡觉给我刷鞋，一次刷一只。怕我夜里上茅房，得有一只脚能蹦。"],
	"bean_lesson":["陈小满|把你家今天各人的起床时间，画在钟面上。","陈小满|爸爸，六点十分。我，四点半。","王姨|你妈那个，咋不画？","陈小满|她昨天就起来了。"],
	"bean_calendar":["王姨|星期六，谁生日？","陈小满|不知道。","王姨|那你给圈起来干啥？","陈小满|师傅说，这天有蛋糕。","师傅|我给你说的是，打月饼那家换了个打蛋糕的机器！","陈小满|哦。","师傅|……我问问他开不开张。"],
	"bean_towel":["陈小满|吴，禾火秋。这个认得，兰。","王姨|你妈刚进车间，人家喊她小吴，她不干。","陈小满|为啥？","王姨|夜里机器轰隆隆，我喊声吴，谁能听得见？","王姨|你喊声兰试试，拐三个弯都能听见。"],
	"bean_lid":["!bean_lid","陈小满|缸底下有没有钱？","师傅|没有。你跟门口穿红背心那个商量好的？","陈小满|他也问？","师傅|他拿个漏勺来捞。","!bean_open"],
	"bean_cloth":["!bean_cloth","陈小满|这块上头小格子，切开的地方滑溜溜的。","师傅|卖豆腐喽。","陈小满|师傅，我拿这块没花的。","师傅|你妈爱吃带边的。","陈小满|她今天换了。","!bean_open","陈小满|我要的。挂在她名下。"],
	"bean_watch":["!bean_tick","陈小满|爷爷给修的闹钟，底下刻了个小小的陈。","师傅|叫他给我换个响点儿的铃。","陈小满|现在这个还不够响？","师傅|它跟我熟了。一响，它就说，睡吧睡吧。"],
	"bean_rock":["陈小满|有一块石头让摸得亮锃锃的。","王姨|当年你妈拿这块儿压咸菜。","陈小满|我们家找了好几天。","王姨|嘘。你给我压一会儿。","陈小满|我往板上使了半天劲儿。底下只多流出来一线水。"],
	"bean_heat":["!bean_cloud","师傅|眼睛别眨。","陈小满|勺子转了一圈，白的还是白的。","陈小满|师傅，点完啦？","师傅|等会儿。","!bean_stir","陈小满|中间空出一小块黄水。旁边都是一片一片的云。","陈小满|我眨了几下眼，云就挤到一块儿去了。","!bean_open"],
	"bean_drip":["!bean_up","陈小满|高架子上吊着个布兜。里头要是装上我，底下刚好露出俩脚。","!bean_drop","师傅|哎，仰着脸干吗？","陈小满|漏下来的那滴正好打在鼻尖上。","!bean_open"],
	"bean_pouch":["王姨|你妈往小兜里放了五毛，等会儿去买油条啊。","陈小满|我有。","王姨|哦，那还我。","陈小满|我说我有兜。","王姨|那你给我把兜看好。"],
	"bean_basin":["王姨|这一盆晾好了。给你留着挑呢。","陈小满|豆浆上头结了层皮。我把长筷子横着搁上去。","!bean_peel"],
	"bean_lift":["陈小满|我把筷子举到眼前。","王姨|第一张，归谁？",["我先从边上咬一口。","把这一张留在妈的碗沿上。","bean_nibble","bean_keep"]],
	"bean_nibble":["!bean_nibble","陈小满|这边归我。","王姨|那边呢？","陈小满|那边……也归我。","王姨|行。你妈走的时候还说，老给她留，这孩子都没吃过一整张。"],
	"bean_keep":["!bean_keep","陈小满|白的底下盖着白的。这样她一喝，总得喝进嘴吧。","王姨|她要换碗呢？","陈小满|我在俩碗里一边搭了一半。"],
	"bean_songbook":["王姨|舌头抵这边。照着窗户上那个眼儿吹。","陈小满|我妈下班走过桥，听见了就会回一声。","!bean_leaf"],
	"bean_echo":["陈小满|有一声儿跟我吹得不一样。","王姨|别急。她走过修车铺，还得再试一次。","!bean_reply"],
	"bean_tape":["!bean_paper","陈小满|窗户上糊着半页晚报。顺着「晚」字底下那个眼儿，能看见大夫家的门。","陈小满|放学了我上他那儿写作业。放假了，王姨给我在缸旁边支一张小床。","!bean_open"],
	"bean_box":["王姨|大筐送食堂，小筐儿给我。","陈小满|我把大筐往她那边一推，底下滚出来一串钥匙。","王姨|我说今天骑回来，怎么一路都是车铃声。"],
	"bean_stem":["!bean_tap","陈小满|槐树上钉着根旧车条。修车的师傅用它挂秤。","陈小满|天还没亮，杆儿底下就挂上一根油条。晃呀晃，晃到他开门。"],
	"beanmorning":["陈小满|后座只垫了半截毯子。另外半截缠在车梁上。","王姨|你妈来了。看见没？那个走着走着就往一边儿歪的。","陈小满|我得喊她。",["妈！车在这儿！","学王姨的腔调喊一声，秋兰！","bean_mum","bean_name"]],
	"bean_mum":["!bean_mum","陈小满|妈！","吴秋兰|哎！","王姨|哎！","陈小满|师傅家的婶儿也跟着答应了一声。","吴秋兰|谁先答应的谁送她上学。","陈小满|妈，放暑假啦。","吴秋兰|哦。那谁先答应的，谁带她去桥上吃油条。","!bean_back","远然|最后谁带你去的？","陈小满|仨人。四根油条。","远然|怎么多一根？","陈小满|你搁哪儿呢？我不吃呀？"],
	"bean_name":["!bean_name","陈小满|秋——兰！","陈小满|她站住了。头一回，我喊她，她没看后座，先看了看身后。","吴秋兰|哎！","陈小满|她走过来，把我往车梁上一抱。","吴秋兰|再喊一声呗。刚才还真以为我同学来了。","!bean_back","远然|你喊了没？","陈小满|我问她，你同学叫什么。","远然|叫什么？","陈小满|王素梅。","远然|王姨？","陈小满|嗯。她俩上学的时候，一人骑半程。"]
}
var land=Land.new()
var peel=preload("res://scripts/play/milk_skin.gd").new()
var leaves=preload("res://scripts/play/five_leaves.gd").new()
var pose=[]
var speaker

static func valid(r):
	if r.get("bean_at","cot") not in Land.START:return false
	if r.get("bean_call","name") not in ["name","mum"]:return false
	if r.get("bean_skin","edge") not in ["edge","middle","fold"]:return false
	if r.get("bean_share","keep") not in ["keep","nibble"]:return false
	if r.has("bean_share") and not r.has("bean_skin"):return false
	if not r.get("bean_arrive",false) is bool:return false
	for k in ["bean_song","bean_draft"]:
		if r.has(k) and (not Call.valid(r[k]) or r[k].is_empty()):return false
	return true

func offer(g,ids):
	if g.phase=="longstreet":ids.append("town_alarm")
	elif g.phase=="beanmorning" and land.running:
		for key in TARGETS:
			if key in ["town_alarm","beanmorning"]:continue
			if key in ["bean_songbook","bean_heat","bean_watch","bean_cloth","bean_drip","bean_tape"] or key not in g.read:ids.append(key)

func scene(g,go):
	if go:
		g.town.leave(g)
		land.enter(g,true)
	else:
		land.leave(g)
		g.read.erase("bean_at")
		g.town.enter(g)
		g.ui.hint_time=.0
		g.ui.date_time=.0
		g.place(TOWN+Vector3(-8.197,.0,-3.567),TOWN+Vector3(-8.988,1.189,-4.776))
		g.town.lane.companion.start(g,TOWN,Vector3(-9.345,.0,-4.243))
		g.girl.rotation.y=1.03
		g.town.delay=6.079

func recall(g,id):
	var r=g.read
	match id:
		"town_alarm":
			if r.has("beanmorning"):
				g.timeline=["!bean_close","陈小满|你把手贴这儿。是不是还没天亮？","!bean_open","!bean_day"]
			elif r.has("town_vat"):
				g.timeline[3]="远然|所以我说我赶不上。"
				g.timeline[4]="陈小满|我赶上过。你往这儿靠。"
		"town_vat":
			if r.has("bean_heat"):g.timeline[5]="远然|我没赶上，小满替我看了。说中间空开一点儿，底下飘的都是云。"
			if not r.has("town_alarm"):
				g.timeline.append("陈小满|哎，柜上那只小红钟还走不走？")
		"town_bench":
			if r.has("bean_lid"):g.timeline+=["陈小满|奶奶叫你回家，手里还拿个漏勺。","远然|我那件红背心是不是穿反了？","陈小满|嗯。那个兜在后脊梁上。"]
		"bean_watch":
			if r.has("bean_lesson"):g.timeline+=["陈小满|那我就给妈妈画两个小钟。一个是昨天的。"]
		"bean_songbook":
			r["bean_at"]="sill"
			if r.has("bean_song"):g.timeline=["陈小满|她再拐一个弯儿，咱们还能对一回。","!bean_leaf"]
			elif r.has("bean_draft"):g.timeline=["王姨|我攥着呢。还用这片儿。","!bean_leaf"]
		"bean_echo":
			if r.bean_song.all(func(hit):return hit[0]!=4):
				g.timeline[0]="陈小满|她学得可像了。连我换气儿的地方都一样。"
				g.timeline[1]="王姨|最高那个你没吹。她就那个学不会。"
		"bean_basin":r["bean_at"]="pan"
		"bean_lift":
			var line={
				"edge":"陈小满|挑得太靠边儿了。上面挂着个小耳朵。",
				"middle":"陈小满|两边一样长。隔着它，王姨门牙缝儿都看得见。",
				"fold":"陈小满|它叠了好几层。我拿门牙轻轻拽了一下。"}
			g.timeline.insert(1,line[r.bean_skin])
		"beanmorning":
			if r.has("bean_song"):g.timeline.insert(1,"!bean_over")
			if r.get("bean_share")=="keep":g.timeline.insert(1,"陈小满|我提了两个碗，一边一个。得把胳膊端平了走。")
			elif r.get("bean_share")=="nibble":g.timeline.insert(1,"陈小满|她离我还有半条街，就指着自己嘴角。我一抹，漏下一小块儿。")
			if r.has("bean_towel"):g.timeline[g.timeline.size()-2]="陈小满|我吸足了气。王姨说，那个字儿拐三个弯都能听得见。"
		"bean_mum","bean_name":
			if r.get("bean_share")=="keep":
				var cut=g.timeline.find("!bean_back")
				g.timeline=g.timeline.slice(0,cut)+["吴秋兰|别抬高，妈够得着。","陈小满|她低头喝了一口。我也低头，从另一头开始吃。"]+g.timeline.slice(cut)
		"town_doctor":
			if r.has("bean_tape"):g.timeline+=["远然|原来从这儿能瞅见卖豆腐的。","陈小满|透过晚报上那个窟窿眼儿，刚好是你的头顶。"]
		"husk_step":
			if r.get("bean_call")=="name":
				g.timeline+=["远然|秋——","陈小满|别喊我妈。","远然|那我喊谁？","陈小满|你同学叫什么都不知道啊？","远然|陈小满！","陈小满|哎！"]
			elif r.get("bean_call")=="mum":
				g.timeline+=["陈小满|奶奶！","远然|门前头有三个老太太，齐刷刷地回头。","陈小满|你信了吧。"]
		"loft_bun":
			if r.has("bean_song"):g.timeline+=["!bean_far","陈小满|嘘。听见没？","吴秋兰|我后来吹得上去了。她老不让我吹那个高的。"]
		"loft_mail":
			if r.get("bean_call")=="name":g.timeline+=["陈小满|我翻过信箱。王姨去年寄给我妈的贺卡，抬头写着秋兰同学。"]
		"june_cards":
			if r.has("bean_song") and not r.has("creek_touch"):
				g.timeline+=["陈小满|特长，隔条街说话。","远然|这算什么特长。","!bean_far","远然|我捏起一片树叶，往嘴边一放。靠窗那排同学一下子全把头抬起来了。"]
		"sendoff":
			if r.has("bean_song") and g.timeline.has("!coach_roll"):
				var i=g.timeline.find("!coach_roll")
				g.timeline=g.timeline.slice(0,i)+["!bean_far","远然|车快开了。她没找出树叶，隔着玻璃拿嘴比了个圆圈。"]+g.timeline.slice(i)

func focus(g,from,at,fov):
	pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible]
	g.girl.hide()
	g.hold_view(from-Vector3.UP*1.58,at,fov)
	g.ui.date_time=.0
	g.ui.hint_time=.0
	g.ui.action=""
	g.ui.dot=false

func back(g):
	if pose.is_empty():return
	g.player.transform=pose[0]
	g.eye.transform=pose[1]
	g.eye.fov=pose[2]
	g.girl.visible=pose[3]
	g.ui.dot=true
	g.focusing=false
	pose.clear()

func music(g,older):
	if is_instance_valid(speaker):speaker.queue_free()
	speaker=Call.listen(g.snd,g.read.bean_song,older)

func event(g,id):
	match id:
		"close":
			focus(g,TOWN+Vector3(-8.061,1.051,-4.392),TOWN+ALARM,37.)
			g.snd.fx("tin",-23.,1.418)
		"open":
			if land.running:
				land.lift=false
				land.cloud=0
			back(g)
		"lid":
			focus(g,P+Vector3(2.526,1.677,-7.633),P+Vector3(3.363,.807,-7.49),48.)
			land.lift=true
		"cloth":focus(g,P+Vector3(2.776,1.325,-8.344),P+Vector3(3.356,.914,-8.474),43.)
		"cloud":
			focus(g,P+Vector3(-2.332,1.859,-4.44),P+Vector3(-2.939,.905,-5.247),58.)
			land.cloud=1
		"stir":land.cloud=2
		"paper":focus(g,P+Vector3(-2.66,1.366,-.379),P+Vector3(-2.163,1.438,1.582),59.)
		"up":focus(g,P+Vector3(-2.314,.872,-1.956),P+Vector3(-1.939,1.671,-2.743),72.)
		"drop":
			land.drop=.291
			g.snd.fx("paddle",-18.,1.457)
		"tick":g.snd.fx("creek_bell",-19.,1.325)
		"tap":g.snd.fx("tin",-14.,1.111)
		"peel":
			peel.begin(g)
			return true
		"nibble","keep":g.read["bean_share"]=id
		"leaf":
			leaves.begin(g)
			return true
		"mum","name":g.read["bean_call"]=id
		"reply","over":music(g,true)
		"far":music(g,false)
	return false
