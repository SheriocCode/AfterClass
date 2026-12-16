extends RefCounted
# The back gate is open once the front one is. No quest flag or harvest
# is needed for the string telephone. Both promises still lead to the hill.
const Bed=preload("res://scripts/world/bean_walk.gd")
const P=Bed.P
const TARGETS={
	"patch_knot":[P+Bed.RAIL,"把两股线搭在桥上","",2.229],
	"patch_glory":[P+Bed.BELL,"凑近牵牛花","",2.189],
	"patch_crate":[P+Bed.BOX,"往狗窝里瞧瞧","",2.091],
	"patch_sack":[P+Vector3(-5.349,.958,-.833),"拍拍旧面口袋","",1.813],
	"patch_vine":[P+Bed.BEDS[0],"和小满摘根黄瓜","",1.905],
	"patch_tomatoes":[P+Bed.BEDS[1],"翻翻西红柿叶子","",1.912],
	"patch_cabbage":[P+Bed.BEDS[2],"敲一敲卷心菜","",2.105],
	"patch_basket":[P+Bed.BASKET,"拎一下柳条篮子","",1.94],
	"patch_tins":[P+Bed.TINS,"和小满试试土电话","",2.108],
	"patch_current":[P+Vector3(-5.934,.902,1.893),"隔着篱笆看河水","",2.251]}
const LINES={
	"patch_glory":["!patch_close","陈小满|你这花赶上我妈了。","远然|每天早起？","陈小满|先把人叫起来。等你上完早读回来，她又睡了。","远然|你妈上夜班？","陈小满|嗯。我小时候不懂，一放学就跑去拍门。","陈小满|后来我就趴楼道里描门下头的光，看她几点把灯拉开。","远然|那你在外头待多久？","陈小满|纸折成四折，画了四扇门。她开门一看，说谁搬楼上来了？","!patch_back"],
	"patch_crate":["!patch_egg","陈小满|怎么还有一个鸡蛋？","远然|你别碰。黄黄在孵。","陈小满|啊？","远然|我五岁的时候想要只小鸡。白白睡得可好，撵都撵不走，就放了一个在它窝里。","陈小满|后来呢？","远然|后来碗里多了半碗鸡蛋羹。小孔里灌的都是醋。","远然|白白没了以后，窝给了黄黄。它一住进去，我妹妹就去灶间摸了个鸡蛋。","陈小满|她几岁？","远然|那年也是五岁。","!patch_back"],
	"patch_sack":["远然|我上小学，奶奶拿这个给我缝了个书包。","陈小满|挨着坐的要是也背这个呢？","远然|巧了。我这边写着特一。","陈小满|另一个呢？","远然|粉。","陈小满|我知道了。你俩一块儿放学吧。"],
	"patch_current":["远然|那年发水，我奶奶站在门槛上捞了颗卷心菜上来。","陈小满|你们家种的？","远然|她把根掰开一看，说上游老马家的。","陈小满|咋认的？","远然|她回家一数，自家的一颗不少。那时候村里种这菜的就两家。"],
	"patch_vine":["陈小满|这根还带着黄花。","远然|你别碰刺儿，我来。","!patch_curl"],
	"patch_tomatoes":["陈小满|我想要个回到家才刚好红透的。","远然|你打算几点回去？","陈小满|先摘。","!patch_red"],
	"patch_cabbage":["远然|奶奶在集上挑这个，都是拿指关节敲。","陈小满|敲敲我听。","!patch_leaf"],
	"patch_basket":["!patch_look","陈小满|你看底下那张纸。","远然|……还真不该拿这张。","陈小满|怎么了？","远然|小学野炊要带的东西。每家报一样，班长给抄的。","陈小满|远然，碗筷。","远然|那年要下雨，改成在教室吃。结果我只带了我自己的。","!patch_back"],
	"patch_tins":["!patch_hush","远然|拿稳，别抢着说。线得抻开。","陈小满|你屋里有电话，怎么还用这个？","远然|那是后来。我跟我妹一人站个墙角，打一下知道了，打两下出来玩。","!patch_double","!patch_back","陈小满|线给我吧。我绕快一点。","陈小满|我在想开学以后。等我妈调班，我姥姥就不住那间屋了。","陈小满|你要还往那头去，就别敲原来那扇门了。","远然|那我上哪儿找你？","陈小满|我还不知道。",
		["先把我家的地址给你。","谁先回来，谁就在桥上系根线。","patch_address","patch_watch"]],
	"patch_address":["!patch_post","远然|往这儿写。门牌十二，写个远字就收得到。","陈小满|等会儿，你用的什么笔？","远然|铅笔。","陈小满|那我回去描一遍。","远然|她在「然」字底下又点了四个点。","陈小满|后头那行写你妹妹的吧。我怕你一个人不回信。"],
	"patch_watch":["!patch_keep","陈小满|那谁知道是谁系的？","远然|我打个死扣。","陈小满|那我带剪子来？","远然|她从手绢的毛边上抽出两根线。一根蓝的，一根白的。","陈小满|你来一次，白的打个结。我来一次，蓝的打个结。","远然|今天算谁的？","陈小满|你把两根都带上。回桥上咱俩试试。"],
	"patch_knot":["!patch_tie","远然|绳子一搭上去，小满的那截就叫风吹跑了。","陈小满|哎，别下去。","远然|她把我那根对折起来。","陈小满|一人一头，拽。","远然|这么短，再来一回就不够系了。","陈小满|我还有一整块手绢呢。","!patch_back"]}
var game=preload("res://scripts/play/pick.gd").new()
var phone=preload("res://scripts/play/peach_line.gd").new()
var pose=[]

func offer(g,ids):
	if not g.north.land.unlocked:return
	var local=g.player.position-P
	if g.read.get("patch_note","")=="keep" and not g.read.has("patch_knot"):ids.append("patch_knot")
	if local.x> -2.816:return
	var river=local.z> -.619
	for key in TARGETS:
		if key=="patch_knot" or key in g.read:continue
		if (key in ["patch_glory","patch_sack","patch_crate"])!=river:ids.append(key)

func stop(g,here,look,angle):
	pose=[g.player.transform,g.eye.transform,g.eye.fov,g.girl.visible,g.north.land.dog.visible]
	g.girl.hide()
	g.north.land.dog.hide()
	g.hold_view(P+here-Vector3.UP*1.58,P+look,angle)

func event(g,id):
	match id:
		"curl","red","leaf":
			game.begin(g,["curl","red","leaf"].find(id))
			return true
		"tie":
			g.north.land.beds.put_back(g.read)
			g.snd.fx("tin",-18.,.92)
			stop(g,Vector3(1.009,1.281,4.823),Bed.RAIL-Vector3.UP*.034,44.)
		"close":stop(g,Vector3(-7.747,1.525,-1.826),Bed.BELL,43.)
		"look":stop(g,Vector3(-8.882,1.119,.506),Bed.BASKET,48.)
		"egg":stop(g,Vector3(-3.758,.716,-3.286),Bed.BOX,44.)
		"hush":stop(g,Vector3(-11.171,1.085,.841),Bed.TINS,46.)
		"double":
			phone.begin(g)
			return true
		"back":
			g.player.transform=pose[0]
			g.eye.transform=pose[1]
			g.eye.fov=pose[2]
			g.girl.visible=pose[3]
			g.north.land.dog.visible=pose[4]
			g.focusing=false
			pose.clear()
		"post","keep":
			g.read["patch_note"]=id
			g.north.land.beds.put_back(g.read)
	return false

func recall(g,id):
	var r=g.read
	var post=r.get("patch_note","")=="post"
	var tied=r.has("patch_knot")
	match id:
		"patch_glory":
			if r.has("noontable"):
				g.timeline[4]="远然|王姨没接你去吃饭？"
				g.timeline[5]="陈小满|接了。有天我惦记给我妈过生日，放了学就往家跑。"
		"patch_basket":
			if r.has("patch_leaf"):g.timeline.insert(1,"远然|我先把卷心菜抱出来。")
			if r.get("patch_red",-1)==0:g.timeline.insert(g.timeline.size()-1,"陈小满|正好，回去拿这张纸包西红柿。")
			if r.get("patch_curl",-1)==1:g.timeline.insert(g.timeline.size()-1,"陈小满|这回你可带够了。车把手就我一个。")
		"patch_address":
			if r.has("patch_basket"):g.timeline.insert(1,"陈小满|借你那张野炊的单子，撕下头这条空白的。")
		"swipe":
			match r.get("patch_taps",-1):
				0:g.timeline.append("远然|那天我没出声，听她在空罐子那头敲的。")
				1:g.timeline.append("远然|我在掌心里轻轻敲了一下。知道了。")
				2:g.timeline.append("远然|还有半句话。出来玩。咱俩往中间走。")
				3:g.timeline.append("远然|两下是我的名字。我把指头搁到玻璃上，想好了她的那三下。")
		"theatre":
			if r.has("patch_sound"):g.timeline.push_front("陈小满|开头响那三下，我拿宿舍的搪瓷缸子试了一个礼拜，也没那棵菜好听。")
		"sendoff":
			if post:g.timeline.insert(1,"陈小满|上回你妹妹给我写信，开头一句，陈小满，你好，我哥也好。")
			elif tied:g.timeline.insert(1,"陈小满|过桥的时候替我数数。我比你多回去了两趟，都是我妈捎我去的。")
		"mailbox":
			if post:g.timeline.insert(1,"远然|我又在背面抄了一遍家里的门牌。四个点，妹妹描了一遍。")
			elif tied:g.timeline.insert(1,"远然|我在信封背面画了道栏杆。蓝线底下加两个结，她应该看得懂。")
		"lastglass":
			var cut=g.timeline.find("!answer_group")
			if cut<0:return
			if post:g.timeline.insert(cut,"远然|妹妹暑假回家要了个抽屉，专放小满寄来的信。我的那几封她说算了，给我本书夹夹吧。")
			elif tied:g.timeline.insert(cut,"远然|村里刷了一回桥。我以为线早没了。上回一摸，油漆底下还硌着个结。")
			elif r.has("patch_note"):g.timeline.insert(cut,"远然|手绢还在老摄像机底下垫着。那天顾着往坡上走，两根线谁都没系。")
