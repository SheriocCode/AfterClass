extends RefCounted
const Yard=preload("res://scripts/world/rain_path.gd")
const Umbrella=preload("res://scripts/play/under_one_roof.gd")
const P=Yard.P
const TARGETS={
	"rain_join":[Vector3(2100.,0.,0.)+Yard.FOLD+Vector3(.0,.794,.0),"拿红伞，和小满一起走","",2.159],
	"eaves":[P+Yard.GRIP,"撑开这把红伞","门边的红伞。也可以从身后楼梯口回去。",2.663],
	"rain_sign":[P+Vector3(-1.259,1.051,.926),"翻一翻借伞的本子","",1.719],
	"rain_shelf":[P+Vector3(1.608,.617,1.19),"收好失物招领的课本","",1.693],
	"rain_desk":[P+Vector3(-2.935,1.491,2.868),"站在值班室外头","",1.713],
	"rain_home":[P+Vector3(.0,1.607,6.266),"回楼上倒水，各自回家","",2.207]}
const LINES={
	"rain_join":["远然|我把红伞从门背后抽出来。伞尖磕了三回水桶。","陈小满|哎，带上桶，省得待会儿还得上来。","!rain_day",
		"远然|楼梯口那张桌上，摊着本借伞登记簿。",
		"陈小满|你要想看看就看。我等你，反正回去也得洗头。"],
	"rain_sign":["远然|七号。借用人，吴秋兰。归还人，陈建国。借出去一天还回来两把。",
		"陈小满|他俩都当是自己给弄丢了，各自赔一把。一个从厂里捎的，一个拿饭票跟人家换的。",
		"远然|那原来那把呢？","陈小满|我带回去了呗。我还拿布头给它缝了个姓。",
		"远然|她把伞面翻了过来。挨着那个陈字，后补了一个吴。"],
	"rain_desk":["值班老师|天这么黑，就抄我这本。把晚自习在校人数报一下。",
		"远然|那头问，走读生还在不在。老师拿铅笔头在玻璃上点了两下，算我俩。",
		"值班老师|还在呢。这边一走我就给你减。"],
	"rain_shelf":["远然|一本地理，两本化学。书脊上全写着丢了的日期。",
		"陈小满|最底下那本打开看看。","失主|明年就换教材了，捡着的同学随便用吧。别撕地图。",
		"远然|地图上，圆规扎着从县里到省城的距离。"],
	"rain_home":["陈小满|伞我拿了啊，明天先放你桌上。","远然|她把伞拎在手里。跑出老远，才想起来要撑。","!adult_day",
		"门卫|小伙子，楼上的灯，是你开的吧？"],
	"eaves":["陈小满|你先举一段。到收发室咱俩换。","远然|我把伞举过头顶。","!rain_start",
		"!rain_song","陈小满|你刚才一路上想说什么来着？",
		"远然|你要的照片。毕业照，还有那张照歪了的。",["你走那天我去车站送你。","你把地址给我。我寄给你。","rain_meet","rain_mail"]],
	"rain_meet":["陈小满|车站？你给我拿多少照片啊，还用你跑一趟。",
		"远然|拿不动我再叫个人。","陈小满|不许叫。","远然|哦。",
		"陈小满|早班车。卖茶叶蛋的摊儿。你来早点，我妈买俩，老把蛋黄剥给我。",
		"远然|那你给我。","陈小满|就等你说这个。","!rain_meet","!coach_morning",
		"远然|考完第二天，我赶到县汽车站。她没在鸡蛋摊儿，在行李台。",
		"陈小满|我刚想叫你来着。画夹怎么都放不进去了。"],
	"rain_mail":["陈小满|那你等一下，我有个好写的。","远然|她拿我手做垫板，在一张练习纸上抄地址。",
		"陈小满|县城，东门外，修表铺，陈小满收。别漏了这个收。我爷爷爱拆信。",
		"远然|你都走了怎么收？","陈小满|信比我先到。我一进门，就有东西等我。",
		"陈小满|你也写一个你的。","!rain_mail","!coach_post",
		"远然|七月一号。县汽车站的邮筒，最后一趟开箱还差一刻钟。",
		"代办员|信封这么鼓，要不上秤称一下？"]}
const LATER={
	"meet":["远然|考完第二天，我买了三只茶叶蛋。小满也买了三只。",
		"远然|她妈在车上问，这六个蛋，怎么只有五个黄。",
		"远然|照片我给了她。那只多出来的蛋黄，一路在我嘴里舍不得咽。"],
	"mail":["远然|我寄过去两张。她寄回来一张，相纸背面画的是我拍照那会儿，眯着眼睛的样子。",
		"远然|往后每年六月，我往修表铺寄一张县中的照片。",
		"远然|她这回画了个空相框。底下写着，最后这张，让别人照。你也站进去。"]}
var yard=Yard.new()
var game=Umbrella.new()
var running=false
var returning=false
var beat=.0
var cursor=0

func enter(g):
	g.june.leave(g)
	g.late=true
	g.last_bus.off()
	g.term.street.hide()
	g.mist.hide()
	g.room.hide()
	g.dad.hide()
	g.ui.band=""
	g.ui.date_card="六月二十八    ·    楼门口"
	g.ui.date_time=3.922
	g.ui.tape_choice=false
	running=true
	game.point=.0
	yard.enter(g)
	Umbrella.Pans.prepare(g.snd)

func leave(g):
	if not running:return
	running=false
	yard.leave(g)

func offer(g,candidates):
	if g.june.running and g.phase=="raincheck":candidates.append("rain_join")
	if running:
		candidates.append("rain_home")
		for id in ["rain_sign","rain_shelf","rain_desk"]:
			if not g.read.has(id):candidates.append(id)

func tick(g,dt):
	if running:yard.tick(g,dt,game.point,g.ui.game==game)
	if not returning:return
	beat-=dt
	if beat>.0:return
	var song=g.read.get("rain_beats",[])
	if cursor>=song.size() or g.phase!="lastglass":
		returning=false
		return
	Umbrella.Pans.strike(g.snd,song[cursor],-16.)
	beat+=Yard.WALK.GAP[cursor]
	cursor+=1

func event(g,cmd):
	match cmd:
		"rain_start":
			game.begin(g,yard)
			return true
		"rain_song":
			if not game.notes.is_empty():
				g.timeline=["远然|刚才那四声，什么意思？","陈小满|有、人、找、你。","远然|谁呀？","陈小满|那还用问。"]+g.timeline
		"rain_meet":
			game.commit(g.read,"meet")
			g.pending=g.station.ARRIVE.meet[0]
		"rain_mail":
			game.commit(g.read,"mail")
			g.pending=g.station.ARRIVE.mail[0]
		"rain_knock":
			returning=true
			cursor=0
			beat=.0
		_:push_error("Unknown eaves cue "+cmd)
	return false

func recall(g,id):
	var r=g.read
	if id=="rain_join" and r.has("june_drip"):g.timeline.push_front("陈小满|刚从书包里拿出来，就忘门后头啦。")
	if id=="eaves":
		if r.has("pouch_names"):g.timeline.push_front("远然|借伞本最后一行的两笔蓝墨水还没干。")
		if r.has("lab_copy"):g.timeline.push_front("远然|还用填家庭住址吗？这回给你留两行。")
	if id=="rain_mail" and r.has("clock_tag"):g.timeline.insert(3,"远然|行。我在名字旁边，再给你画两根小辫儿。")
	if not r.has("rain_reply"):return
	if id=="lastdesk":
		g.timeline=g.timeline.slice(0,1)+LATER[r.rain_reply]+g.timeline.slice(1)
	if id=="lastglass":
		var cut=g.scenario.anchor(g.timeline,"anyone")
		if cut<0:return
		var answer=[]
		if r.get("rain_beats",[]).size()==4:
			answer=["!rain_knock","远然|雨点敲在窗台的铁皮上。我听完第四下，把门推开了。"]
			answer.append("远然|有、人、找、你。我记着呢。" if r.rain_beats==Yard.WALK.CALL else "远然|这是我那天瞎编的。她一声也没敲错。")
		if r.rain_reply=="mail":answer.append("远然|我把相机搁在窗台上，找了个能坐进去的位置。")
		else:answer.append("远然|往车站去的路，站在这扇窗前只能看见一半。剩下那一半我走过去。")
		g.timeline=g.timeline.slice(0,cut)+answer+g.timeline.slice(cut)
