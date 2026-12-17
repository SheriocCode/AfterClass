extends RefCounted
# Only keeps objects the player has already handled. The two pictures are read
# from the same save bytes used in the art exhibition and the adult scene.
const Print=preload("res://scripts/ui/paper_ink.gd")
const Wave=preload("res://scripts/audio/score.gd")
const LastPic=preload("res://scripts/chapters/afterimage.gd")
var empty_room
var station=0
var boat_port=""
const Scale=preload("res://scripts/play/scale.gd")
var kg=0
var pulled=false
var arcs=[]
var route_dots=[]
var together=false
var list_blank=false
var folded=0
var wiped=false
const PAGES=8
const SHIFT=Vector2(-603,-361)
const BLUE=Print.BLUE
const RED=Print.RED
const TEAL=Print.TEAL
const PLACE=preload("res://scripts/chapters/atlas_data.gd").PLACE
const Ledger=preload("res://scripts/ui/lunch_copy.gd")
const Back=preload("res://scripts/ui/margins.gd")
const Keys=preload("res://scripts/audio/tin_keys.gd")
const SHEET=Vector2(936,330)
const CORNER=Rect2(774,624,342,79)
const REMINDER=Rect2(-5,86,528,115)
var folded_back=false
var reveal=false
var voices=[]
var tune=[]
var beat=-1
var delay=0.
var day_read={}
var slate_chosen=3
var comic=preload("res://scripts/play/borrow.gd").new()
var railing
var new_year=[]
var flip=0.
var ribbon=false

func load_chime(g):
	Keys.load_keys(g)
	if voices.is_empty():
		for i in 4:
			var key=AudioStreamPlayer.new()
			key.process_mode=Node.PROCESS_MODE_ALWAYS
			g.ui.add_child(key)
			voices.append(key)
	for j in 4:voices[j].stream=g.snd.bank.rerecord if j<2 else g.snd.bank.tine

var fish_page=preload("res://scripts/ui/paw_page.gd").new()
var lamp_page=preload("res://scripts/ui/lamp_page.gd").new()
var figures=preload("res://scripts/ui/paper_figures.gd").new()
var traveller=preload("res://scripts/ui/july_copy.gd").new()
var wet_note=preload("res://scripts/ui/wet_note.gd").new()
var clock_stub=preload("res://scripts/ui/clock_stub.gd").new()
var trace=preload("res://scripts/ui/soft_disk.gd").new()

func stop():
	if is_instance_valid(railing):railing.queue_free()
	trace.stop()
	clock_stub.stop()
	wet_note.stop()
	traveller.stop()
	lamp_page.stop()
	fish_page.stop()
	beat=-1
	for voice in voices:voice.stop()

func play(g):
	if entries[cursor][5]=="borrowed":
		comic.setup(g,day_read,true)
		return
	if entries[cursor][5]=="railing":
		if is_instance_valid(railing):railing.queue_free()
		else:railing=preload("res://scripts/audio/banister.gd").repeat(g.snd,day_read.loft_rhythm,true)
		return
	if entries[cursor][5] in ["journey","addressed"]:
		folded_back=false
		traveller.unfold()
		rustle()
		return
	if entries[cursor][5]=="byline" and day_read.has("fish_grid"):
		folded_back=false
		fish_page.play()
		return
	if entries[cursor][5]=="lamp":
		folded_back=false
		lamp_page.play()
		return
	if entries[cursor][5]=="rain":
		if not day_read.rain_beats.is_empty():
			folded_back=false
			wet_note.ring(g,day_read)
		return
	if entries[cursor][5]=="clock":
		folded_back=false
		clock_stub.ring(g,day_read)
		return
	if entries[cursor][5]=="keyboard":
		folded_back=false
		trace.play(day_read)
		return
	if entries[cursor][5]!="duet" or tune.size()!=8:return
	var running=beat>=0
	stop()
	if running:return
	load_chime(g)
	beat=0
	delay=0.

func play_step(dt):
	if beat<0:return
	delay-=dt
	if delay>0.:return
	if beat==16:
		beat=-1
		return
	var pitch=Keys.CALL[beat] if beat<8 else tune[beat-8]
	if pitch>=0 and preload("res://scripts/audio/sound.gd").can_mix():
		var voice=voices[(beat%2)+(0 if beat<8 else 2)]
		voice.pitch_scale=pow(2.,pitch/12.)
		voice.volume_db=-13.5
		voice.play()
	delay+=Keys.PERIOD
	beat+=1

func turn_over():
	traveller.stop()
	folded_back=not folded_back
	flip=.241
	rustle()

var opened=false
var entries=[]
var cursor=0
var start=0
var heading=""
var date=""
var hint=""
var photo
const Summer=preload("res://scripts/play/three_seconds.gd")
var clippings={}
var latest=""
var negative
var lent=1
var quote=[]
var menu=0
var rally=0
var radio=""
var art
var sound
var turn=0.
var direction=1.
var over=-1
var now=0.
var final=false
func prepare(ui,stream):
	sound=AudioStreamPlayer.new()
	sound.stream=stream
	sound.volume_db=-14.
	sound.process_mode=Node.PROCESS_MODE_ALWAYS
	ui.add_child(sound)
func add(page,stamp,name,left,right,kind=""):
	entries.append([page,stamp,name,left,right,kind])
func collect(g):
	var r=g.read
	day_read=r.duplicate()
	tune=r.get("duet",[]).duplicate()
	new_year=r.get("eve_paper",[])
	slate_chosen=r.get("slate_keep",3)
	quote=r.underline if g.ui.replay.safe_quote(r.get("underline")) else []
	photo=null
	art=null
	entries.clear()
	negative=null
	add("抬头","九月一日","错 题 本","开学领了四本，写上名字好交。","这一本的最后一页，归我自己用。","cover")
	if r.has("rail_wait"):
		together=r.rail_wait
		arcs=r.get("rail_marks",[])
		add("车窗","县中","栏杆上跑的人","后面那个背了个红书包。","我一慢，她就越过去了。" if together else "我看见她的书包挂住了。","crossing")
	if r.has("bus"):
		add("七路","六月","最后一班车","毕业四年，七路还在跑。","后门那个坏铃，比我坐车的年头还长。","ticket")
	if r.has("looseleaf"):
		add("书包钩","九月一日","今天的同桌","她把我爸画高了一点儿。","我把她的名字在值日表上抄了一遍。","duty")
	list_blank=r.has("empty_list")
	wiped=r.get("rubbed",false)
	if r.has("sunspot"):
		add("检查表","九月廿二","第二节","表蒙子一晃。黑板后面有个操场。","这一页让我擦起毛了。" if r.get("rubbed",false) else "拿指甲写下的名字，反着看。","watch")
	elif r.has("empty_list"):
		add("检查表","九月廿二","第二节","她去洗了把脸。我把表翻过来了。","下了操，谁也不用签字。","watch")
	if r.has("duty"):
		add("值日表","十月十三日","暗 号","敲两下。我先下楼，或者她先下楼。","没说过要是哪天谁都没敲，该怎么办。","knocks")
	fish_page.remember(r)
	if r.has("fish_by"):
		var tag=fish_page.Board.title(r)
		add("草稿纸","十月十三日","猫的理想","署名    "+(tag if tag!="" else "空着"),"把这张放在后黑板上，别擦。","byline")
	if r.has("pouch_way"):
		add("路线表","十月十三日","一式两联","我画到站牌，她在旁边又添了一条。","蓝的交了。红的还在这里。","way")
	if r.has("cap"):
		add("蓝瓶盖","十月十三日","压线算到","我把她的红盖撞出去了。" if r.has("bumped") else ("这一回是我自己弹中的。" if r.has("landed") else "她拿指甲比了一下，叫我轻点儿弹。"),"她把校门往前挪了一指头，正好。","caps")
	if r.has("lab_keys"):
		var record=trace.note(r)
		add("十七号机",trace.DATE,record[0],record[1],record[2],"keyboard")
	if r.get("frequency") is int and r.frequency>=0 and r.frequency<6:
		station=r.frequency
		add("听力卷","试音","留到散场","英语老师怕我们把电池装反。","我怕她开机就听见我点的歌。","fm")
	if r.has("doorstep"):
		add("门把手","四〇二","家长签字","那张卷子比我先回了家。","里头拧，外头也拧。谁也开不了门。","keyhole")
	if r.has("west_card"):
		lent=clampi(int(r.west_card),1,3)
		add("借阅单","课间","借你十分钟",["她把眼镜摘了，够不着闹钟。","他拿了球拍，顺手给我一只。","他爸下工，得摸黑下脚手架。"][lent-1],"还书日期那格，李佳说别填。","minutes")
	if r.has("west_mix"):
		radio={"quiet":"示范带","live":"窗外的球声","phone":"值班室电话","empty":"十分钟空带","blend":"两路重叠"}.get(r.west_mix,"试音带")
		add("试音带","课间","不许剪接","示范、现场、分机。","收音机旁边的钟，停了十分钟。","air")
	if r.has("west_proof"):
		var raw=r.get("west_negative")
		var published=r.get("west_pin")==true
		if not published and raw is PackedByteArray and raw.size()==702*468:
			negative=ImageTexture.create_from_image(Image.create_from_data(702,468,false,Image.FORMAT_L8,raw))
		add("西楼照","课间","第三十七张","阅览室前，坐着一个人。" if r.west_proof=="double" else "相纸上只留下了走廊。","交给值周组。原件没退。" if published else "相片干了。纸卷起来了。","handed" if published else "negative")
	if r.has("west_rally"):
		rally=clampi(int(r.west_rally),1,7)
		add("球台","课间","我接住了","总说最后一板。","再打两下，晚饭就送来了。","pings")
	if r.has("west_face"):
		add("雨廊","课间","水面下面","我爸等我的时候，坐得真直。","放学就到这儿接他。","fold")
	folded=r.get("covered",0)
	if folded:
		add("反面","十一月十日","倒扣着传","明明空着的桌子，挨个儿响了一遍。","我的这张，小满照着我的手心折的。" if r.has("findname") else "手搭在纸上，能感觉到有人在拽。","carbon")
	if r.has("morning"):
		var n=0
		if r.get("copies") is int:n=clampi(r.copies,0,999)
		add("最后一题","十一月十日","漏印的选项","交卷时发现，手心有一圈锯齿印。","写到第 "+str(37+n)+" 页，才把那个零补上。","zero")
	var last=int(r.get("meal_place",-1))
	if r.has("dish"):
		menu=clampi(int(r.dish),0,2)
		var txt=["窗边的书本上还别着她的发卡。","李佳把计算器调成了静音。","那张卷子要找老师的妈妈签字。","阿姨给我换了个带盖的杯子。"][clampi(last,0,3)] if r.has("meal_place") else "找个座位，先吃点热的。"
		add("早饭","七点三十七",["烙饼拌汤","豆腐脑","小米粥"][menu],"一食堂   ·   "+["一号窗口","二号窗口","三号窗口"][menu],txt,"bill")
	if r.has("paw_mark"):
		add("领条","一食堂","代领稿费","签收    "+fish_page.Cat.SIGNERS[r.paw_mark],"它把爪子抬起来的时候，纸有点潮。","receipt_cat")
	if r.has("meal_pick"):add("饭卡","回收台","谁的饭卡","背面那串数字，我没拍下来。","周三有鸡腿。","mealcard")
	if r.has("extension"):
		add("分机","十一月十日","机修二班","问他吃没吃饭。他说，包子。" if r.has("asked_lunch") else "头一回打到车间。电流声好响。","以后给家里打电话，好像都得先吸气。","phone")
	if r.has("charcoal"):
		var im=g.spring.read_drawing(r.charcoal)
		if not im.is_empty():art=ImageTexture.create_from_image(im)
		add("画纸","十一月十一日","一长一短","她说长的那个是她，短的才是我。","这张纸，刚好够我们两个人写名字。","sketch")
	if not tune.is_empty():
		add("琴谱","十一月十一","米袋上面的琴","前八拍是小满。","后八拍也是小满。" if r.get("duet_by_her") else "后八拍我弹的。","duet")
	if r.has("trial_row"):add("试机","十一月十一","婚礼摄影","音像店的电视在拍门口。","等我转过来，椅子上多了三张牌。","trial")
	if r.has("snack"):
		add("学生票","十一月十一日","在背面写的","两条鱼挤一块儿，倒挺像个八。" if r.has("fish") else "字写歪了，想再写一张。","她把票夹进本子里了。","fish" if r.has("fish") else "promise")
	if r.has("book"):
		add("画本","十二月十五日","第三张画","她低头画我低头的样子。","难怪我们俩的脖子都酸。","third")
	var window=lamp_page.Beam.picked(r)
	if window>=0:
		add("投影片","十二月十五日","谁来接","天黑了。去"+lamp_page.Beam.SIGN[2][window]+"。",lamp_page.MINE[window],"lamp")
	if r.has("player"):
		add("随身听","十二月十五日","两面的磁带","B 面的早晨，鞋印停在一条白线上。","站在原地按 F 翻回 A 面，再敲两下。","tape")
	if r.has("called"):
		add("点名册","一九九二年","我在这儿","点完名，门卫把书包送到教室。","他替我把书包装反了，搭扣朝里。","arrived")
	if r.get("seat_for","")=="row":
		add("临时座","十二月十五日","还多一个","我垫好的那条腿，又开始晃。","多出来的那个，声音还没变。","seated")
	elif r.get("seat_for","")=="door":
		add("临时座","十二月十五日","在门外听","爸没签过到。门底下有一小截没亮。","我把他那件蓝大褂搭在椅背上。","porch")
	if r.has("porter_signed"):
		add("登记簿","十二月十五日","第七排","我把她妈妈的姓写错了。","她拿走了笔，自己写了全名。","register")
	if r.has("porter_thread") or r.has("porter_spare"):
		add("红毛线","十二月十五日","师傅给的那截" if r.has("porter_thread") else "晾干自取","右边多留了半尺。" if r.get("porter_thread")=="sleeve" else ("把线绕进笔管里。" if r.has("porter_thread") else "两只手套也分左右。"),"一只挂在门把手旁。" if r.get("porter_spare")=="nail" else ("搪瓷缸套了一件红毛衣。" if r.has("porter_spare") else "我替她举了一小会儿。"),"wool")
	if g.heard and not r.has("porter_asked"):
		add("原带","十二月十五日","没播完的话","她说给我买一支好点儿的笔吧。","录音的最后，车铃响了两声。" if r.has("bell_twice") else "最后那一句，我回去又听了一遍。","source")
	if g.wish:
		add("回执","十二月十五日","背 面","这行字写得小，怕爸爸看不清。","他停了好一会儿才说话。" if r.has("father") else "我写在自己的手背上。","say" if g.wish==1 else "door")
	if r.has("saddle"):
		add("后座","十二月十五日","焊好的车架","爸推车的时候，两只手都攥在车把上。","到家才知道，手套一直在我书包里。","bike")
	if r.has("monday"):
		add("小纸条","十二月十八日","铅笔头","胶布缠了两圈，拇指的位置有个窝。","再写小一点，又够写一个学期了。","stub")
	if not new_year.is_empty():
		add("窗花","腊月廿九","红纸折三折","先贴四角。奶奶叫我隔张报纸按。","她学我，把眼睛凑近一个小孔。" if r.has("summer_window") else "等到夏天，不知道还剩多少红。","rosette")
	if r.has("eve_message"):
		add("电话旁","除夕","三十八号","初六改初四。","退了六名，家长也来。" if r.eve_message=="note" else "一响铃我就接。","errand")
	if r.has("stapler"):
		add("校刊","四月十三日","作 者","那张纸，借了快半年，终于还我了。","写岔了也挺好。" if r.has("byline") else "编辑说，这笔名挺好记。","byline" if r.has("byline") else "sticks")
	if Ledger.real(r):
		var entry=Ledger.front(r)
		var event=Ledger.Work.result(r)
		add("小饭桌","五月一日",Ledger.TITLE[event],entry[0],entry[1],"lunch")
	if r.has("watch_time"):
		var note=clock_stub.note(r)
		add("取钟单","五月一日",clock_stub.Beat.SEAT[clock_stub.Beat.index(r)],note[0],note[1],"clock")
	clippings.clear()
	latest=r.get("north_cut","")
	for id in Summer.SUBJECTS:
		var images=r.get("north_reel",{}).get(id,[])
		var film=[]
		for frame in images:
			var still=Summer.develop(frame)
			if still:film.append(still)
		if film.is_empty():continue
		clippings[id]=film
		var public_cut=latest==id and not r.get("north_alone",true)
		var caption="班会上放的那三秒。" if public_cut else "只在原带上听得见。"
		if public_cut and r.north_muted:caption="班会短片，声音关了。"
		add("河湾","七月廿九" if r.has("north_shift") else "七月廿六",Summer.SUBJECTS[id],caption,"有人喊我。镜头歪了一下。" if id!="shells" else "黄黄的前爪跟我的鞋，挨得好近。","clip_"+id)
	if r.has("husk_shot"):
		var film=[]
		for frame in r.husk_shot:
			var still=Summer.develop(frame)
			if still:film.append(still)
		if film:
			clippings["imagined"]=film
			var at=preload("res://scripts/play/keep_watch.gd").watch_time(r.husk_time)
			var note={"flowers":"眨了一下眼，花转过来了。","roof":"月亮刚好从电线底下掉下来。","chair":"她说，花在那边儿。"}[r.husk_watch]
			add("院里",at,"借来的一夜",note,"这一截，我没往班里交。","clip_imagined")
	boat_port=r.get("ferry_port","")
	if boat_port!="":
		add("电影票","九月廿一","下雨的晚上","船从桥底下过。我们把桃儿洗干净。" if boat_port=="bridge" else "船开过了他家，他爸已经走到路口。","田昊说他看见了三条鱼。" if r.get("ferry_hidden") else "查寝的阿姨也给了一块糖。","lantern")
	if r.has("loft_ate"):
		add("梨把儿","元旦","谁吃了一大半",["我捞了个带叶的。","我挑了最黑的。","给我留的那个，磕过。"][r.loft_ate],"小满说我俩都咬着了核。","stem")
	if not r.get("loft_rhythm",[]).is_empty():
		add("铝勺","元旦","三楼到一楼","勺子一响，她姥姥就来接。","还没到楼下。小满让我走慢一点。" if r.loft_rhythm.size()<33 else "一到门口，身后的铁栏杆还在响。","railing")
	if r.has("loft_page"):
		add("小人书","元旦","借 一 天","她借给我整整一本。","扉页上写，借期一天。","borrowed")
	route_dots=r.get("glide_line",[])
	if r.has("flight"):
		var label_to=preload("res://scripts/play/airflow.gd").NAMES[r.flight]
		add("志愿表","四月","第一志愿，"+label_to,"谁的先落，谁去还拍。","掌心全是她手上蹭来的蓝印子。" if r.get("alongside") else "两架黄的。我的明明是白的。","pilot")
	if r.has("bags"):
		add("考试袋","五月三十一","一人一份","光是写「远」字，墨都洇到背面。","我打开它，那两根带子还是缠一起。","zip")
	if r.has("walkout"):
		add("通校证","五月三十一","离校记录","二十一点四十七分。","东楼梯有两个人的脚步。" if r.has("returned_signal") else "保安问我，怎么不再等等。","two_pass" if r.has("returned_signal") else "one_pass")
	var data=r.get("class_print")
	if data is PackedByteArray and data.size()==540*360*3:
		photo=ImageTexture.create_from_image(Image.create_from_data(540,360,false,Image.FORMAT_RGB8,data))
		add("底片","六月","编号  037","相机里最后一张。我留下来了。",("那天，谁也没说寄到哪儿。" if r.has("rain_reply") else "寄到哪儿那一栏，一直没填。"),"photo")
	if r.get("paper_bill",false):
		pulled=r.get("paper_torn",false)
		kg=Scale.Stand.weighed(r.get("paper_sold",[]),pulled)
		add("旧书摊","六月","八毛钱一斤","阿姨说，这个票给你拿着。","一长条名字刚好够做书签。" if pulled else ("书包一点也没轻。" if kg==0 else "可别把钥匙卖了。"),"balance")
	if r.has("slate_keep"):
		var reminder=["她说要是破音，我就在下面跟着唱。","六点的闹钟，纸刚好能遮住。","他爸那天也得往镜头里站一回。","这两扇窗，一扇高一扇低。"][slate_chosen]
		add("描图纸","六月廿八","等考完了，我想",reminder,"揭下来，手上也全是字。","tracing")
	if r.has("june_cards"):add("同学录","六月廿八","二十年后","我先写的学校。","她越过中间那条线，在我这边写了时间。","address")
	if r.has("rain_reply"):
		var wet=wet_note.note(r)
		add("借伞簿","六月廿八","两个人的伞",wet[0],wet[1],"rain")
	if r.has("coach_case"):
		var item=traveller.Bag.NAMES[r.coach_case.find(-1)]
		add("行李签","七月初十","第一班车","帆布箱合上了。","她自己抱着"+item+"。","journey")
	if r.has("coach_letter"):
		var bits=r.coach_letter[0]
		var stamp=traveller.Mail.STAMPS[r.coach_letter[1][0]]
		add("平信","七月初一","寄到修表铺","头一张贴的是"+stamp+"。",str(traveller.Mail.grams(bits))+" 克     "+str(traveller.Mail.price(bits))+" 角    本埠","addressed")
	empty_room=LastPic.photo(r)
	if empty_room:
		add("相机","六月","还在不在","留给自己一张。" if r.get("recent_to")=="me" else "同学录好久没这么热闹了。","照片左上角，二〇〇六年六月。" if r.get("recent_era")==2006 else "拍摄日期，二〇〇〇年十月十三日。","recent")
	if r.has("lastdesk"):
		add("旧课桌","六月","最后一页","两把椅子剩下一把。","我把那张小车票摊在手心。","return")
	if not quote.is_empty():
		add("车票背面","我抄下的","留一句话","那天的话就留在这儿吧。","后来我再也买不到这种车票。","underline")
func open(g):
	collect(g)
	opened=true
	reveal=false
	folded_back=false
	flip=0.
	ribbon=false
	final=g.ui.final
	for row in PLACE:
		if g.phase in row[0].split(" "):
			date=preload("res://scripts/chapters/atlas_data.gd").when(row[1],g.read)
			heading=row[2]
			break
	if g.phase in ["satchel","answer"] and g.park.band==1:
		date="1992    07:10"
		heading="早读   起跑线"
	hint="在西楼走走，按 X 可原路返回" if g.ui.west else g.current_clue()
	if g.ui.west:
		heading="西楼   课间十分钟"
		date="2000.10     雨"
	if g.ui.tape_choice:hint="去前面签字，或先回身去听原带。"
	if final:hint="把本子合上。放学了。"
	cursor=entries.size()-1
	start=maxi(0,entries.size()-PAGES)
	now=0.
	turn=.0
	over=-1
	g.pause_game(true)
	rustle()
func rustle():
	if preload("res://scripts/audio/sound.gd").can_mix():
		sound.pitch_scale=1.076 if cursor%2 else .85
		sound.play()
func close(g):
	stop()
	day_read={}
	clippings.clear()
	negative=null
	opened=false
	g.pause_game(false)
	photo=null
	art=null
	if final:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
func select(n):
	var before=cursor
	cursor=clampi(n,0,entries.size()-1)
	if cursor!=before:
		stop()
		folded_back=false
		flip=0.
		turn=.258
		direction=1. if cursor>before else -1.
		start=clampi(cursor if direction>0 else cursor-PAGES+1,0,maxi(0,entries.size()-PAGES)) if abs(cursor-before)>=PAGES else clampi(start,maxi(0,cursor-PAGES+1),cursor)
		rustle()
func input(g,ev,key,click):
	if comic.opened:
		comic.input(g,ev,key,click)
		return
	var wheel=ev.button_index if ev is InputEventMouseButton and ev.pressed else -1
	if key==KEY_I and not g.ui.final:
		close(g)
		g.ui.pocket.open(g)
		return
	if key in [KEY_B,KEY_I,KEY_ESCAPE,KEY_TAB] or wheel==MOUSE_BUTTON_RIGHT:
		close(g)
		return
	if key==KEY_F:turn_over()
	if key==KEY_H:reveal=not reveal
	if key==KEY_R:play(g)
	if key in [KEY_RIGHT,KEY_D,KEY_DOWN,KEY_SPACE,KEY_E] or wheel==MOUSE_BUTTON_WHEEL_DOWN:select(cursor+1)
	if key in [KEY_LEFT,KEY_A,KEY_UP] or wheel==MOUSE_BUTTON_WHEEL_UP:select(cursor-1)
	if key==KEY_PAGEUP:select(cursor-PAGES)
	if key==KEY_PAGEDOWN:select(cursor+PAGES)
	if key==KEY_HOME:select(0)
	if key==KEY_END:select(entries.size()-1)
	if ev is InputEventMouse:
		var pos=ev.position-(g.ui.size*.5+SHIFT)
		over=-1
		for j in range(mini(PAGES,entries.size()-start)):
			if row(j).has_point(pos):over=j+start
		ribbon=CORNER.has_point(pos) or Rect2(-295.,-302.,590.,604.).has_point(face(g.ui).affine_inverse()*ev.position)
		if click:
			if over>=0:select(over)
			elif REMINDER.has_point(pos):reveal=not reveal
			elif Rect2(494,621,228,86).has_point(pos) and entries[cursor][5] in ["duet","keyboard","clock","rain","lamp","byline","journey","addressed","borrowed","railing"]:play(g)
			elif Rect2(-28,613,159,83).has_point(pos):select(cursor-PAGES)
			elif Rect2(299,613,177,83).has_point(pos):select(cursor+PAGES)
			elif ribbon:turn_over()
			elif not Rect2(-64,-36,1358,756).has_point(pos):close(g)

func row(j):
	return Rect2(0,214+48*j,453,47)
func advance(dt):
	if not opened:return
	if comic.opened:
		comic.tick(dt)
		return
	turn=maxf(0.,turn-dt)
	flip=maxf(0.,flip-dt)
	now+=dt
	play_step(dt)
	trace.tick(dt)
	clock_stub.step(dt)
	wet_note.tick(dt)
	traveller.advance(dt)
	lamp_page.tick(dt)
	fish_page.tick(dt)

func label(ui,words,x,y,px=25,col=BLUE,centre=true):
	Print.ink(ui,words,Vector2(x,y),px,col,centre)
func rule(ui,x,y,w,c=Print.RULE,width=1.):
	Print.line(ui,x,y,w,c,width)
func stroke(ui,pts,c=BLUE,w=2.1):
	var path=PackedVector2Array()
	for j in range(0,pts.size(),2):path.append(Vector2(pts[j],pts[j+1]))
	ui.draw_polyline(path,c,w,true)
func ticket(ui,kind):
	Print.paper(ui,Rect2(-184,-84,368,168),Color("bac5a8"))
	for x in [-172.,172.]:
		for i in range(10):
			ui.draw_circle(Vector2(x,-68+15*i),3.8,Color("746a51"))
	ui.draw_rect(Rect2(-158,-69,316,138),TEAL,false,1.7,true)
	if kind=="ticket":
		label(ui,"县 客 运 公 司",0,-34,21,TEAL)
		label(ui,"7   路      伍 角",0,14,33,TEAL)
		label(ui,"县中    至    老书店",0,50,21,TEAL)
		Print.oval(ui,Vector2(112,-33),64,61,Color(RED,.63))
	elif kind=="fish":
		label(ui,"十二月十六日    九点",0,-22,25)
		for i in [0,1]:
			var k=119*i-81
			stroke(ui,[k,33,k+20,17,k+46,16,k+65,29,k+48,42,k+17,43,k,33,k-20,18,k-20,46,k,33])
			ui.draw_circle(Vector2(k+49,26),2.6,BLUE)
	elif kind=="return":
		label(ui,"县中    ·    老书店",0,-27,23,TEAL)
		bicycle(ui,Vector2(0,16),.5)
	else:
		label(ui,"十二月十六日",0,-23,26)
		label(ui,"等  我",0,35,40)
	Print.tape(ui,Vector2(6,-75),126,-.065)
func bicycle(ui,at,scale=1.):
	for p in [Vector2(-95,39),Vector2(95,39)]:
		Print.oval(ui,at+p*scale,115*scale,115*scale,BLUE,2.8)
		ui.draw_circle(at+p*scale,5*scale,BLUE)
		for j in 9:ui.draw_line(at+p*scale,at+(p+Vector2.from_angle(j*TAU/9.)*55.)*scale,Color(BLUE,.65),1.2,true)
	for path in [[-95,39,-27,-47,9,39,-95,39],[-24,-42,62,-26,9,39],[95,39,52,-69,72,-86,97,-87],[-61,-47,-8,-47],[-125,-28,-51,-28,-98,39]]:
		var pts=PackedVector2Array()
		for i in range(0,path.size(),2):
			pts.append(at+Vector2(path[i],path[i+1])*scale)
		ui.draw_polyline(pts,BLUE,2.95*scale,true)
	Print.oval(ui,at+Vector2(9,39)*scale,33*scale,33*scale,BLUE,2.1*scale)
func keepsake(ui,kind,sheet):
	if kind=="stem":
		figures.chalk(ui,"frozen",sheet,now,Vector2(-169,-63),.974)
		return
	if kind in ["railing","borrowed"]:
		figures.chalk(ui,"iron" if kind=="railing" else "little",sheet,now,Vector2(-169,-81),.974)
		if kind=="railing":
			var steps=day_read.loft_rhythm
			for j in steps.size():
				var x=-149.+303.*j/maxi(1,steps.size()-1)
				var y=112.-3.4*preload("res://scripts/audio/banister.gd").LADDER[steps[j][0]]
				ui.draw_line(Vector2(x,y),Vector2(x,149.),Color(TEAL,.53),1.423,true)
				ui.draw_circle(Vector2(x,y),3.37,BLUE)
		else:
			label(ui,"中册　　陈小满　远然",9,119,23)
		return
	if kind in ["byline","receipt_cat"]:
		fish_page.draw(ui,day_read,kind)
		return
	if kind=="lamp":
		lamp_page.draw(ui,day_read)
		return
	if kind in ["journey","addressed"]:
		traveller.draw(ui,day_read,kind)
		return
	if kind=="rain":
		wet_note.draw(ui,day_read)
		return
	if kind=="clock":
		clock_stub.draw(ui,day_read)
		return
	if kind=="keyboard":
		trace.draw(ui,day_read)
		return
	if kind=="lunch":
		Ledger.draw(ui,day_read)
		return
	if kind=="way":
		var way=preload("res://scripts/play/waybill.gd")
		for j in 2:
			var ink=BLUE if not j else TEAL
			var pts=way.sheet(day_read.pouch_way,j==1)
			var row=-81.+124.*j
			label(ui,"学校那张" if j else "我们俩",0,row-31,24,ink)
			for i in pts.size():
				var a=Vector2(lerpf(-184.,184.,float(i)/(pts.size()-1)),row)
				if i>0:ui.draw_line(a-Vector2(368./(pts.size()-1),0),a,ink,1.5,true)
				ui.draw_circle(a,5.25,ink,true,-1,true)
				label(ui,way.PLACES[pts[i]][0],a.x,row+38,26,ink)
			if not j:stroke(ui,[-188,row+8,-55,row+7,103,row+5,194,row+8,170,row+13],RED,1.64)
		return
	if kind=="rosette":
		var pattern=preload("res://scripts/play/rosette.gd")
		pattern.draw_ink(ui,new_year,Vector2(2,4),104.,Color("a7794e68"),-.037)
		pattern.draw_ink(ui,new_year,Vector2(0,0),104.,Color("b13529"),-.037)
		return
	if kind=="duet":
		for i in 2:
			var y=-69.+i*122.
			var line=Keys.CALL if i==0 else tune
			label(ui,"小 满" if i==0 else "远 然",-212,y,22,TEAL,false)
			for j in 8:
				var x=-135.+j*49.
				var tone=line[j]
				var playing=beat==i*8+j+1
				label(ui,Keys.NAMES[tone] if tone>=0 else "—",x,y,26,RED if playing else BLUE)
				if playing:Print.oval(ui,Vector2(x,y-11.),46,42,RED,1.8)
				var ink=Color("43655675") if tone<0 else Color("37567599")
				stroke(ui,[x-9,y+19,x-8,y+37,x+5,y+37,x+11,y+31],ink,2.1)
		return
	if kind=="tracing":
		var face_word=preload("res://scripts/play/slate_face.gd")
		var p=slate_chosen
		var border=PackedVector2Array()
		for j in 25:border.append(Vector2(-222.+18.*j,-83.+sin(j*3.)*1.34))
		for j in 25:border.append(Vector2(212.-18.*j,91.+cos(j*1.77)*1.54))
		ui.draw_colored_polygon(border,Color("f3edd1b3"))
		for i in 3:rule(ui,-199,-43+i*46,379,Color("697b7969"))
		label(ui,face_word.NAMES[p],0,-20,29,TEAL)
		label(ui,face_word.WANT[p],2,33,26,Color("735c46"))
		label(ui,face_word.WANT[p],1,32,26,BLUE)
		Print.tape(ui,Vector2(-183,-84),97,-.192)
		return
	if kind=="address":
		Print.paper(ui,Rect2(-201,-112,408,224),Color("dbd8c0"))
		label(ui,"通  讯  录",3,-70,26,TEAL)
		for j in 3:rule(ui,-163,-5+j*42,336,Color("879999"))
		label(ui,"县    中",0,-12,28,BLUE)
		label(ui,"第二节下课",11,28,26,Color("25365c"))
		Print.oval(ui,Vector2(31,20),177,51,RED,1.5)
		return
	if kind=="trial":
		for i in 3:
			var x=-106+i*112
			stroke(ui,[x-23,-54,x-21,85,x-21,11,x+39,24,x+39,81,x+41,23,x+55,4,x+55,55,x+55,5,x-2,-9,x-21,11],BLUE)
			stroke(ui,[x+3,-41,x+3,-8,x-20,12,x-20,-55,x+2,-41],TEAL,3.)
		label(ui,"12  /  15",.0,121,21,RED)
		return
	if kind.begins_with("clip_"):
		var key=kind.trim_prefix("clip_")
		var roll=clippings[key]
		var index=floori(fmod(now,3.)*roll.size()/3.)%roll.size()
		var shell=Color("172327")
		var frame=Rect2(-230,-131,456,239)
		ui.draw_rect(frame.grow(6.),Color("475151"))
		ui.draw_rect(frame,shell)
		for x in [-230.,226.]:
			for y in [-131.,108.]:
				ui.draw_circle(Vector2(x,y),6.44,Color("475151"))
		ui.draw_texture_rect(roll[index],Rect2(-202,-124,400,225),false)
		ui.draw_circle(Vector2(-215,-11),5.,Color("111519"))
		ui.draw_circle(Vector2(-214,-12),2.,Color("334453"))
		ui.draw_line(Vector2(211,-36),Vector2(211,25),Color("ccd2c8"),2.7)
		var n=(index+1.)/roll.size()
		ui.draw_line(Vector2(-202,105),Vector2(-202.+400.*n,105),Color("c39b41"),2.2)
		Print.tape(ui,Vector2(-211,-113),101,-.55)
		label(ui,"00:03   /   "+preload("res://scripts/chapters/atlas_data.gd").summer(day_read),2,159,23,TEAL)
		if latest==key:Print.checkmark(ui,Vector2(175,133),1.)
		return
	if kind=="carbon":
		for n in 3:
			var y=-131+96*n
			if not folded&(1<<n):continue
			var x=-216+((n+1)%3)*17
			Print.paper(ui,Rect2(x,y,362,89),Color("ded1ac"))
			rule(ui,x+10,y+20,342,Print.RED)
			rule(ui,x+33,y+71,255,BLUE,1.532)
			label(ui,"上月回执",x+68,y+51,19,RED)
			label(ui,["田  昊","李  佳","王  杰"][n],x+194,y+59,33,Print.BLUE)
			Print.oval(ui,Vector2(x+309,y+42),59,58,RED,1.37,.071)
			label(ui,"收",x+309,y+50,25,RED)
		Print.tape(ui,Vector2(146,127),105,-.47)
		return
	if kind=="watch":
		Print.paper(ui,Rect2(-218,-141,391,289),Color("d6d8af"))
		label(ui,"眼保健操检查记录", -18,-88,28,RED)
		rule(ui,-195,-72,333,RED,1.5)
		rule(ui,-195,-67,333,RED,1.)
		for i in 5:rule(ui,-192,-45+36*i,326,TEAL)
		for at in [-191.,-142.,-6.,55.,135.]:stroke(ui,[at,-45,at,99],TEAL,1.1)
		label(ui,"姓名",-81,-19,22,RED)
		if not list_blank:
			label(ui,"远 然",-82,17,27,Color("a39874" if wiped else "565947"))
			label(ui,"陈 小 满",-70,53,23,Color("9e9774"))
		for y in [-85.,96.]:
			ui.draw_rect(Rect2(65,y-87,73,158),Color("436e63"))
			for j in 17:rule(ui,68,y-84+9*j,64,Color("67948c"),2.)
		var p=Vector2(102,6)
		ui.draw_circle(p,75.,TEAL)
		ui.draw_circle(p,67.,Color("dfc387"))
		ui.draw_circle(p,61.,Color("ede2bf"))
		for i in 12:
			var d=Vector2.UP.rotated(i*PI/6.)
			ui.draw_line(p+d*49.,p+d*57.,TEAL,2.7,true)
		stroke(ui,[139,9,102,6,142,-16],BLUE,3.6)
		stroke(ui,[102,6,77,-36],RED,1.5)
		ui.draw_circle(p,5.,RED)
		Print.tape(ui,Vector2(-216,-132),102,-.166)
		return
	if kind in ["seated","porch"]:
		Print.paper(ui,Rect2(-203,-167,421,322),Color("dfd7b4"))
		label(ui,"家 长 到 会 记 录",5,-115,29,RED)
		rule(ui,-171,-100,362,RED,2.3)
		rule(ui,-171,-95,362,RED)
		label(ui,"应到    48       实到    48",0,-50,25,BLUE)
		if kind=="seated":
			stroke(ui,[99,-69,142,-53,99,-56,130,-61,108,-49],RED,2.3)
			label(ui,"49",157,-59,35,RED)
		else:
			Print.oval(ui,Vector2(112,-58),67,44,RED,2.4)
		rule(ui,-174,-29,364,TEAL)
		stroke(ui,[-52,129,-54,83,21,70,73,85,69,134],BLUE,3.)
		stroke(ui,[-54,83,-10,99,73,85,73,89,-12,104,-54,88],BLUE,1.7)
		stroke(ui,[-10,99,-9,142,0,144],BLUE,3.)
		stroke(ui,[-54,86,-64,-1,8,-13,21,70],BLUE,3.1)
		stroke(ui,[-60,33,11,20,13,28,-60,39],BLUE)
		stroke(ui,[-59,20,-60,6,6,-4,7,10,-59,22],BLUE,2.)
		stroke(ui,[-45,5,-54,-4,-65,0,-70,32,-67,81,-83,86,-93,39,-89,14,-81,1,-61,-7,-44,-6,-39,4],TEAL,3.)
		stroke(ui,[-93,72,-67,68,-67,76,-88,80],TEAL)
		if kind=="seated":
			stroke(ui,[-29,145,8,138,-18,135,-1,142,-23,142],RED)
			Print.oval(ui,Vector2(-13,137),65,33,RED,1.7)
		else:
			stroke(ui,[40,13,161,-2,166,76,95,85],BLUE)
			stroke(ui,[93,96,125,94,133,90,163,87],RED,3.5)
		Print.tape(ui,Vector2(-219,-137),121,-.514)
		return
	if kind=="pilot":
		Print.paper(ui,Rect2(-197,-163,394,274),Color("efe4c7"))
		label(ui,"高 三 年 级   ·   摸 底",-3,-126,21,TEAL)
		for h in range(6):rule(ui,-176,-105+h*38,346,Color(TEAL,.45),1.)
		for x in [-176,-94,69,170]:stroke(ui,[x,-105,x,85],Color(TEAL,.45),1.)
		label(ui,"北墙",-135,-73,20,TEAL)
		label(ui,"看台",-135,74,20,TEAL)
		var path=PackedVector2Array()
		for a in route_dots:path.append(Vector2(-13.+a.x*2.48,64.-a.y*1.556))
		if path.size()>1:ui.draw_polyline(path,BLUE,2.1,true)
		if not path.is_empty():Print.oval(ui,path[-1],22,21,RED,1.66,.071)
		stroke(ui,[87,37,182,-29,143,56,121,32,87,37,182,-29,122,32,113,61,143,56],RED,2.2)
		Print.tape(ui,Vector2(-189,-143),92,-.372)
		label(ui,"这一格填在哪儿？",3,154,24,BLUE)
		return
	if kind=="crossing":
		Print.paper(ui,Rect2(-222,-148,428,252),Color("d8d4b2"))
		rule(ui,-209,-97,401,TEAL)
		label(ui,"7 路    后 排 靠 窗",-25,-112,21,BLUE)
		var ink=Color("546865")
		for x in range(-188,192,13):
			stroke(ui,[x,25,x,79],ink,1.)
		rule(ui,-194,24,386,TEAL,3.)
		rule(ui,-194,78,387,TEAL,2.)
		for x in [4.56,11.4,18.24,25.08,34.20,43.32,50.16,59.28]:
			ui.draw_rect(Rect2(-187+x*5.,13.,9.,12.),RED)
		for v in arcs:
			var x=-188.+5.*v
			stroke(ui,[x,24,x+6,9,x+11,5,x+17,24],BLUE,1.9)
		for n in 2:
			var c=RED if n else BLUE
			var x=(172. if together else -119.) if n else 132.
			ui.draw_circle(Vector2(x,-29),9.,c)
			stroke(ui,[x-7,-3,x,-21,x+10,-13,x+14,-21],c,3.8)
			stroke(ui,[x,-20,x-10,-17,x-16,-10],c,3.5)
			stroke(ui,[x-21,12,x-15,15,x-7,-3,x+6,4,x+11,21],c,4.)
		label(ui,"我好像没跟谁讲过这事。",12,153,23,BLUE)
		Print.tape(ui,Vector2(-208,-121),112,-.426)
		return
	if kind=="balance":
		Print.paper(ui,Rect2(-211,-145,335,267),Color("eee0c1"))
		label(ui,"东门旧书收购", -42,-89,30,RED)
		rule(ui,-184,-65,275,RED,1.6)
		rule(ui,-184,-60,275,RED)
		label(ui,"净重     "+str(kg)+" 克",-45,-17,25,BLUE)
		label(ui,"合计     %.2f 元"%(Scale.cents(kg)*.01),-45,35,25,BLUE)
		label(ui,"2002 年 6 月   学生联",-46,86,22,RED)
		if pulled:
			Print.paper(ui,Rect2(104,-194,112,377),Color("d8cba8"))
			for i in 8:
				rule(ui,107,-151+i*46,106,Color("86765e"),1.2)
				label(ui,["姓名","陶森","吴薇","远然","陈科","乔丹","李想","陈小满"][i],159,-163+i*46,24,BLUE)
			Print.oval(ui,Vector2(159,-32),86,41,RED,2.)
		else:
			Print.oval(ui,Vector2(87,36),102,84,RED,2.)
			label(ui,"复 核",86,45,24,RED)
		Print.tape(ui,Vector2(-211,-127),141,-.356)
		return
	if kind=="lantern":
		Print.paper(ui,Rect2(-191,-98,382,198),Color("e8cb8c"))
		label(ui,"三 〇 六     今 晚 一 场",0,-49,25,RED)
		rule(ui,-163,-26,331,RED)
		label(ui,"下雨的晚上",0,16,30,TEAL)
		label(ui,"桥洞底下" if boat_port=="bridge" else "路口第二家",0,64,21,RED)
		Print.oval(ui,Vector2(119,51),59,48,RED,2.)
		label(ui,"已  检",117,58,19,RED)
		Print.tape(ui,Vector2(-164,-89),127,-.119)
		return
	if kind=="recent":
		Print.paper(ui,Rect2(-211,-139,422,281),Color("fcf3d9"))
		ui.draw_texture_rect(empty_room,Rect2(-198,-126,396,222.75),false)
		label(ui,"三  班    /    原 图",0,127,21,TEAL)
		Print.tape(ui,Vector2(-84,-135),155,.036)
		return
	if kind=="bill":
		Print.paper(ui,Rect2(-134,-171,268,347),Color("f6f1dc"))
		label(ui,"县第一中学  一食堂",0,-116,26,TEAL)
		label(ui,"11月13日   07:37",0,-76,21,BLUE)
		rule(ui,-109,-51,218,BLUE)
		label(ui,["烙饼拌汤","豆腐脑   油条","小米粥   馒头"][menu],0,-7,25,BLUE)
		label(ui,["2.00","2.50","1.50"][menu],0,42,33,RED)
		rule(ui,-109,65,218,BLUE)
		label(ui,"远    然",0,102,23,TEAL)
		for i in 37:ui.draw_rect(Rect2(-99+i*5,121,1.6+fmod(i*i*.3,2.),25),Print.DARK)
		Print.tape(ui,Vector2(-57,-161),135,-.159)
		return
	if kind=="mealcard":
		Print.paper(ui,Rect2(-179,-111,355,222),Color("c8d5ba"))
		ui.draw_rect(Rect2(-179,-96,355,61),TEAL)
		label(ui,"县第一中学      饭 卡",0,-55,26,Color("f0e6cb"))
		label(ui,"一  6      二  6",0,18,24,BLUE)
		label(ui,"三  8.5",3,69,29,BLUE)
		Print.tape(ui,Vector2(3,63),254,-.075)
		Print.oval(ui,Vector2(26,57),71,46,RED)
		return
	if kind=="underline":
		ui.replay.ticket(ui,quote,483.)
		return
	if kind in ["two_pass","one_pass"]:
		Print.paper(ui,Rect2(-180,-119,360,230),Color("eee0ae"))
		ui.draw_rect(Rect2(-180,-119,360,62),Color("2b625c"))
		label(ui,"县第一中学   通校证",0,-78,26,Color("f0e2bc"))
		label(ui,"远  然",-86,9,31,BLUE)
		label(ui,"21:47    东楼梯",0,78,24,TEAL)
		Print.oval(ui,Vector2(73,0),105,81,RED,2.4)
		label(ui,"两人" if kind=="two_pass" else "已出",74,9,26,RED)
		Print.tape(ui,Vector2(-125,-103),106,-.266)
		return
	if kind=="zip":
		Print.paper(ui,Rect2(-196,-114,392,231),Color("efe5c5"))
		ui.draw_rect(Rect2(-196,-109,392,19),Color("376b73"))
		for i in range(41):rule(ui,-188+9*i,-102,6,Color("b2cebb"),3.)
		ui.draw_rect(Rect2(123,-115,43,31),Color("998265"))
		label(ui,"远 然",-56,-21,32,BLUE)
		rule(ui,-139,28,244,Color("3b4353"),13.)
		rule(ui,-137,28,15,Color("a8a391"),10.)
		ui.draw_rect(Rect2(-136,52,256,34),Color("b4c9cb"))
		for j in range(23):
			var p=Vector2(-130+j*11,52)
			ui.draw_line(p,p+Vector2(0,8 if j%5 else 16),Color("53534e"),1.6)
		ui.draw_rect(Rect2(85,-61,51,68),Color("b75944"))
		ui.draw_rect(Rect2(85,-49,51,37),Color("ebe5cf"))
		return
	if kind in ["ticket","fish","promise","return"]:
		ticket(ui,kind)
		return
	if kind=="keyhole":
		Print.paper(ui,Rect2(-165,-133,330,259),Color("d8c5a1"))
		label(ui,"二 年 三 班    ·    远 然",0,-83,24,BLUE)
		for i in 5:rule(ui,-148,-56+i*32,296,Print.RULE)
		label(ui,"家长签字",0,-19,26,TEAL)
		label(ui,"妈，我在门外。",0,48,27,RED)
		Print.oval(ui,Vector2(1,37),254,58,RED,1.76,.03)
		Print.tape(ui,Vector2(-73,-122),127,-.124)
		return
	if kind=="fm":
		Print.paper(ui,Rect2(-168,-137,336,261),Color("f0ebd4"))
		label(ui,"高 二 英 语    听 力",0,-87,22,TEAL)
		rule(ui,-138,-72,276,TEAL)
		label(ui,"FM     %.1f"%(Wave.CHANNELS[station]*.1),0,-15,31,BLUE)
		Print.oval(ui,Vector2(0,-26),196,58,RED,1.9,-.109)
		label(ui,"《"+Wave.TITLES[station]+"》",0,48,28,BLUE)
		label(ui,"F8    还能改答案",0,99,21,RED)
		Print.tape(ui,Vector2(-107,-130),134,-.145)
		return
	if kind=="air":
		Print.paper(ui,Rect2(-196,-115,392,222),Color("40534d"))
		Print.paper(ui,Rect2(-177,-92,354,97),Color("e8ddb9"),false)
		label(ui,"校园广播   ·   三班   02",0,-57,21,TEAL)
		label(ui,radio,0,-15,25,RED)
		for side in [-1,1]:
			ui.draw_circle(Vector2(side*98,54),29.,Color("d8cca7"))
			ui.draw_circle(Vector2(side*98,54),17.,Print.DARK)
		rule(ui,-97,79,193,Color("161f21"),3.)
		return
	if kind=="minutes":
		Print.paper(ui,Rect2(-210,-132,420,264),Color("eee0b8"))
		for j in 5:rule(ui,-191,-69+j*44,382,Color("a49377"))
		label(ui,"课间借阅簿    二年三班",0,-88,24,TEAL)
		for j in 3:
			label(ui,["李 佳","王 杰","田 昊"][j],-128,-39+j*44,22)
		var y=-48+(lent-1)*44
		label(ui,"借   十   分   钟",69,y+9,23,RED)
		ui.draw_rect(Rect2(-21,y-18,177,38),RED,false,2.)
		Print.tape(ui,Vector2(-151,-132),114,-.21)
		return
	if kind in ["fold","handed"]:
		Print.paper(ui,Rect2(-202,-114,404,228),Color("e7d8b2"))
		label(ui,"西 楼    ·    家 长 证" if kind=="fold" else "校 刊    ·    留 稿 联",0,-56,24,TEAL)
		rule(ui,-184,-31,368,Color(TEAL,.72))
		label(ui,"远 然 家 长" if kind=="fold" else "第 37 号   已收",0,42,29,RED)
		Print.oval(ui,Vector2(0,29),221,64,RED,1.86)
		return
	if kind=="pings":
		ui.draw_rect(Rect2(-187,-136,374,262),Color("386561"))
		ui.draw_rect(Rect2(-181,-129,362,248),Color("f4ecd4"),false,3.)
		rule(ui,-180,-7,360,Color("f4ecd4"),2.)
		for j in range(rally):
			var x=58*(j-3)
			ui.draw_circle(Vector2(x,(-49 if j%2==0 else 45)+14*cos(j)),12.,Color("fdc76c"))
		label(ui,str(rally)+"    板",0,160,23,TEAL)
		return
	if kind in ["sketch","photo","negative"]:
		var f=negative if kind=="negative" else (photo if kind=="photo" else art)
		Print.paper(ui,Rect2(-211,-149,422,304),Color("fcf3d9" if kind=="photo" else "f5ebcf"))
		if f:
			var height=275 if kind=="sketch" else 258
			ui.draw_texture_rect(f,Rect2(-194,-136,388,height),false)
		else:label(ui,"未冲印" if kind=="negative" else "这张借我两天。",0,8,29)
		Print.tape(ui,Vector2(-126,-144),123,-.232)
		Print.tape(ui,Vector2(162,137),128,-.462)
		if kind=="photo":label(ui,"东 门    2002.06",0,145,18)
		if kind=="negative":label(ui,"西 楼      课 间     037",0,145,18)
		return
	if kind=="caps":
		rule(ui,-217,21,429,Color("fdf9e7"),10.)
		rule(ui,-223,26,432,Color("b7ad90"),2.)
		Print.blue_lid(ui,Vector2(-72,10),51.)
		Print.blue_lid(ui,Vector2(83,27),51.,true)
		Print.oval(ui,Vector2(-7,16),348,174,Color(RED,.73),2.4)
		label(ui,"都   到   了",94,128,22,RED)
		return
	if kind in ["tape","source"]:
		Print.paper(ui,Rect2(-174,-107,348,214),Color("353c3c"))
		Print.paper(ui,Rect2(-159,-89,318,142),Color("e8dec1"),false)
		rule(ui,-155,-49,310,RED,5.)
		label(ui,"十二月十五日    原带" if kind=="source" else "1992    语文    第三册",0,-60,22,Color("3a3434"))
		ui.draw_rect(Rect2(-115,-31,230,66),Color("414543"))
		for i in [-1.,1.]:
			var at=Vector2(i*79,1)
			ui.draw_circle(at,24,Color("e6dbc0"))
			ui.draw_circle(at,16,Color("3f3f39"))
			for j in 8:ui.draw_circle(at+Vector2.from_angle(j*TAU/8.+.2)*16.,3.9,Color("e6dbc0"))
		label(ui,"A" if kind=="source" else "B",-135,12,32,RED)
		label(ui,"家长会   用完请倒回",0,85,20,Color("e6dbc0"))
		return
	if kind=="register":
		Print.paper(ui,Rect2(-195,-125,391,249),Color("e6d7b7"))
		label(ui,"送 物 登 记",0,-88,23,RED)
		for k in 5:rule(ui,-181,-62+k*39,361,Color(RED,.46),1.28)
		for x in [-67,54]:stroke(ui,[x,-62,x-1,94],Color(RED,.56),1.35)
		var rows=[["送到班级","家长姓名","物件"],["高二三班","远万平","烤红薯"],["高二三班","吴秋兰","手套"]]
		for j in 3:
			var row=rows[j]
			var y=-44+39*j
			for i in 3:label(ui,row[i],[-126,-6,118][i],y,22,RED if y==-44 else BLUE)
		stroke(ui,[-46,52,-32,58,-15,51,20,49,38,50],Color(BLUE,.66),1.99)
		return
	if kind=="wool":
		Print.paper(ui,Rect2(-199,-112,398,225),Color("eadaba"))
		figures.chalk(ui,"hank" if day_read.has("porter_thread") else "mittens",sheet,.0,Vector2(-169,-53),.937)
		return
	if kind=="bike":
		bicycle(ui,Vector2.ZERO,1.16)
		return
	if kind=="errand":
		var direct=day_read.get("eve_message")=="note"
		Print.paper(ui,Rect2(-184,-121,368,247),Color("eee3c7"))
		for j in 6:rule(ui,-168,-87+j*37,336,Color(TEAL,.36),1.16)
		for x in [-155,81,131]:stroke(ui,[x,-87,x,98],Color(RED,.38),1.14)
		label(ui,"门  市  部      日  账",0,-92,21,TEAL)
		label(ui,"豆油     两斤",-55,-59,22,Color("506068"))
		label(ui,"醋         一瓶",-55,-23,22,Color("506068"))
		label(ui,"·   ·   ·",110,-27,20,TEAL)
		stroke(ui,[1,-121,2,-46,0,82,0,123],Color("a3998079"),2.65)
		label(ui,"给王杰     初四回学校",-13,48,24,BLUE)
		label(ui,"退六个。父亲也来。" if direct else "回个电话。远然等。",-12,87,24,BLUE)
		Print.tape(ui,Vector2(-126,-118),94.,-.102)
		return
	if kind=="third":
		Print.paper(ui,Rect2(-154,-156,305,298),Color("e1d9b9"))
		var graphite=Color("514f49db")
		for j in 12:
			ui.draw_circle(Vector2(-139,-127+j*22),3.4,Color("8f8371"))
			stroke(ui,[-157,-126+j*22,-149,-129+j*22,-138,-127+j*22],TEAL,1.59)
		# The side view in her sketchbook, looking down at the folded slip.
		for line in [[-76,-51,-79,-82,-61,-109,-26,-123,1,-118,25,-103,34,-73,21,-78,19,-71,4,-85,-8,-71,-24,-87,-37,-70,-43,-60],
				[-79,-70,-68,-44,-55,-28,-59,-8,-86,6,-106,32,-112,70],
				[-54,-62,-49,-70,-40,-67,-39,-58,-46,-46,-53,-52],
				[20,-78,22,-60,34,-44,24,-40,21,-22,17,-13,1,-15,-24,-21,-42,-37],
				[-18,-18,-23,1,13,29,21,46],[2,-58,10,-53,17,-52],[14,-33,21,-31],
				[-68,-5,-47,16,-25,9,-8,45],[-91,32,-60,47,-47,69,12,68,36,57,51,68],
				[-98,49,-87,74,-68,90,-18,89,14,82,16,71],[44,78,68,86,115,73,74,62,65,65],
				[45,76,66,72,72,81],[-105,95,91,89,117,91]]:
			stroke(ui,line,graphite,1.86)
		for k in 10:stroke(ui,[-73+7*k,-85,-48+6*k,-109,-29+4*k,-103],Color(graphite,.28),1.)
		label(ui,"三",120,119,24,RED)
		return
	if kind=="knocks":
		ui.draw_rect(Rect2(-198,-89,396,178),Color("426456"))
		ui.draw_rect(Rect2(-196,-86,392,172),Color("916747"),false,7.)
		label(ui,"放 学 以 后",0,-24,27,Color("f4edcf"))
		label(ui,"等  一  下",0,25,33,Color("f4edcf"))
		for j in [-1.,1.]:Print.oval(ui,Vector2(j*15,55),11.,11.,Color("dbc478"))
		return
	Print.paper(ui,Rect2(-187,-116,374,232),Color("f5e9ca"))
	var small=kind in ["say","door","phone","arrived","zero"]
	for i in 5:rule(ui,-159,-68+39*i,318,Color("c6b99a"))
	if kind=="cover":
		label(ui,"语    文",0,-40,38,TEAL)
		label(ui,"高  二  （ 三 ） 班",0,1,22,TEAL)
		label(ui,"姓 名    远 然",0,40,25)
		label(ui,"二〇〇〇年秋",0,77,22,TEAL)
	elif kind=="duty":
		label(ui,"星 期 五      值 日 生",0,-35,24,TEAL)
		label(ui,"陈小满     远 然",0,38,29)
		Print.oval(ui,Vector2(3,29),256,71)
	elif kind=="stub":
		label(ui,"远 然 收",4,-39,25)
		stroke(ui,[-102,31,-84,20,-31,20,-31,43,-84,43,-102,31],Color("aa793c"),3.)
		ui.draw_rect(Rect2(-31,19,152,24),Color("7c9587"))
		for j in 6:ui.draw_line(Vector2(-44+6*j,17),Vector2(-40+6*j,45),Color("bfa47a"),5.)
	elif kind in ["byline","sticks"]:
		label(ui,"校 刊    第 四 期",0,-35,25,TEAL)
		label(ui,"远 陈 然 满" if kind=="byline" else "筷    子",0,34,34)
		label(ui,"留样",107,88,19,RED)
		Print.oval(ui,Vector2(107,81),57,35)
	elif small:
		var words={"door":"进我屋之前，先敲敲门。","say":"听我把一句话说完。","phone":"机修二班    0 3 7","arrived":"应到  37     实到  37","zero":"迟到    0    分钟"}[kind]
		var top={"door":"家长会回执","say":"家长会回执","phone":"厂总机    转分机","arrived":"二（三）班   早读","zero":"第 37 页    共 37 页"}[kind]
		label(ui,top,0,-36,23,TEAL)
		label(ui,words,0,39,25)
		if kind=="zero":Print.oval(ui,Vector2(1,31),52,50)
		elif kind=="phone":Print.oval(ui,Vector2(81,30),122,46)
		else:Print.checkmark(ui,Vector2(106,76))
	Print.tape(ui,Vector2(-133,-100),127,-.39)
func face(u):
	var lift=(turn/.258)*19. if u.bob else 0.
	var angle=-.023+sin(cursor*4.21)*.015
	var fold=(1.-.085*sin(PI*flip/.241)) if u.bob else 1.
	return Transform2D(angle,Vector2(fold,1.),0.,u.size*.5+SHIFT+SHEET+Vector2(lift*direction,0.))

func paper(u,pos):
	var w=Color("abb6a899")
	var sheet=PackedVector2Array([Vector2(-302,-307),Vector2(287,-312),Vector2(306,-292),Vector2(302,307),Vector2(-297,312)])
	for k in 2:
		var a=pos*Transform2D(.025-.053*k,Vector2(2.,7.-3*k))
		u.draw_set_transform_matrix(a)
		u.draw_colored_polygon(sheet,Color("7b8076") if k==0 else Color("9e9f8b"))
	var page=PackedVector2Array()
	page.append_array(PackedVector2Array([Vector2(-291,-312),Vector2(257,-312),Vector2(301,-271),Vector2(301,305),Vector2(-289,308)]))
	for j in range(108):
		page.append(Vector2(-291.+cos(j*1.491)*1.32+sin(j*1.89)*2.102,304.-j*5.743))
	u.draw_set_transform_matrix(pos)
	u.draw_colored_polygon(page,Color("c9c8b5") if folded_back else Color("cfceb8"))
	for i in 14:
		var v=Vector2(-273.,-228.+38.9*i)
		u.draw_line(v,v+Vector2(574.,-1.96),Color(TEAL,.284),1.,true)
	u.draw_line(Vector2(-245,-311),Vector2(-243,307),Color(RED,.382),1.3,true)
	u.draw_line(Vector2(-244,-240),Vector2(300,-242),Color(RED,.53),1.7,true)
	for i in 9:
		var at=Vector2(-270.,-270.+66.5*i)
		u.draw_circle(at,4.81,Color("405050"),true,-1,true)
		u.draw_arc(at+Vector2(0,1),5.26,.3,3.2,19,w,1.1,true)
	var crease=PackedVector2Array([Vector2(257,-311),Vector2(255,-267),Vector2(301,-271)])
	u.draw_colored_polygon(crease,Color("929782"))
	crease[1]=Vector2(259,-271)
	u.draw_colored_polygon(crease,Color("e0dcca"))

func draw(ui):
	if comic.opened:
		comic.draw(ui)
		return
	var d=ui.press
	var mid=ui.size*.5
	var base=mid+SHIFT
	var full=Rect2(Vector2.ZERO,ui.size)
	var note=entries[cursor]
	var milky=Color("e1dfcc")
	var glow=Color("ffdaa0")
	var gray=Color("b8c8bd")
	ui.draw_texture_rect(d.shadow,full,false)
	ui.draw_rect(full,Color("0b1a23ab"))
	ui.draw_texture_rect(ui.grad,Rect2(0,ui.size.y*.61,ui.size.x,ui.size.y*.39),false,Color(1,1,1,.67))
	ui.draw_set_transform(base)
	d.print_ink(ui,"错题本",Vector2(2,62),49,milky,d.hand,0,2)
	d.print_ink(ui,"远　然",Vector2(181,59),23,gray,d.hand,0,1)
	d.print_ink(ui,date,Vector2(483,58),22,gray,d.narrow,2,1,203)
	if reveal:
		var wrapped=d.wrap_line(hint,d.hand,23,519.)
		for i in wrapped.size():d.print_ink(ui,wrapped[i],Vector2(7,130+i*33),23,glow,d.hand,0,1,552)
	else:
		d.print_ink(ui,heading,Vector2(7,131),26,milky,d.hand,0,1,523)
		d.print_ink(ui,"H    想想往哪儿走" if not final else "H    这一页的字",Vector2(7,171),21,gray,d.narrow,0,1)
	for j in range(PAGES):
		var r=row(j)
		var i=start+j
		if i>=entries.size():continue
		var at=r.position+Vector2(16,32)
		var ink=glow if i in [over,cursor] else milky
		if i==cursor:d.corner(ui,at+Vector2(-9,-10),glow)
		d.print_ink(ui,"%02d"%(i+1),at+Vector2(18,-1),21,glow if i==cursor else gray,d.narrow,1,1)
		d.print_ink(ui,entries[i][0],at+Vector2(77,0),30 if i==cursor else 26,ink,d.hand,0,1,201)
		d.print_ink(ui,entries[i][1],at+Vector2(418,-1),22,ink if i==cursor else gray,d.hand,2,1,157)
	var ink=glow if ribbon else milky
	d.print_ink(ui,"往前翻",Vector2(2,661),23,gray if start==0 else milky,d.hand,0,1)
	d.print_ink(ui,"往后翻",Vector2(450,661),23,gray if start+PAGES>=entries.size() else milky,d.hand,2,1)
	d.print_ink(ui,"%d   /   %d"%[cursor+1,entries.size()],Vector2(222,660),21,gray,d.narrow,1,1)
	if note[5] in ["journey","addressed"]:
		var check="看随身件" if note[5]=="journey" else "看信里夹的"
		d.print_ink(ui,"R    放回去" if traveller.hold and not folded_back else "R    "+check,Vector2(583,707),23,glow,d.hand,1,1)
	if note[5]=="byline" and day_read.has("fish_grid"):
		d.print_ink(ui,"R    看到最后" if fish_page.t>=0 else "R    从头下",Vector2(583,707),23,glow,d.hand,1,1)
	if note[5] in ["borrowed","railing"]:
		var replay="R    读这本书" if note[5]=="borrowed" else ("R    停在这儿" if is_instance_valid(railing) else "R    听栏杆响")
		d.print_ink(ui,replay,Vector2(583,707),23,glow,d.hand,1,1)
	if note[5]=="lamp":
		d.print_ink(ui,"R    停在这儿" if lamp_page.t>=0 else "R    再放一遍",Vector2(583,707),23,glow,d.hand,1,1)
	if note[5]=="rain" and not day_read.rain_beats.is_empty():
		d.print_ink(ui,"R    停在这儿" if wet_note.when>=0 else "R    再敲四声",Vector2(583,707),23,glow,d.hand,1,1)
	if note[5]=="clock":
		d.print_ink(ui,"R    停在这儿" if clock_stub.at>=.0 else "R    听听饭铃",Vector2(583,707),23,glow,d.hand,1,1)
	if note[5]=="keyboard" and not day_read.lab_keys.is_empty():
		d.print_ink(ui,"R    停在这儿" if trace.time>=.0 else "R    重走一遍",Vector2(583,707),23,glow,d.hand,1,1)
	if note[5]=="duet":
		d.print_ink(ui,"R    听到这儿" if beat>=0 else "R    听听这两句",Vector2(583,707),23,glow,d.hand,1,1)
	d.print_ink(ui,"F    翻回正面" if folded_back else "F    看背面的字",Vector2(SHEET.x,707),23,ink,d.hand,1,1)
	var pose=face(ui)
	paper(ui,pose)
	if folded_back:
		var voices_back=Back.note(note[5],day_read)
		d.print_ink(ui,note[0]+"背后",Vector2(-215,-257),25,TEAL,d.hand,0,0,221)
		d.print_ink(ui,voices_back[0],Vector2(244,-259),23,BLUE,d.narrow,2,0,218)
		var left=Vector2(-165,-81)
		for i in 3:
			var pt=left+Vector2(8*sin(i*2.655+cursor),77.7*i)
			d.print_ink(ui,voices_back[i+1],pt,32 if ui.large else 30,BLUE,d.hand,0,0,418)
		ui.reply.pencil(ui,Vector2(-168,82),Vector2(168,78),Color(BLUE,.46),1.22)
	else:
		d.print_ink(ui,note[2],Vector2(21,-253),35,BLUE,d.hand,1,0,455)
		var sheet=pose*Transform2D(.046 if cursor%2 else -.043,Vector2(23,-28))
		ui.draw_set_transform_matrix(sheet)
		keepsake(ui,note[5],sheet)
		ui.draw_set_transform_matrix(pose)
		for i in 2:
			var pt=Vector2(27,193+39*i)
			d.print_ink(ui,note[3+i],pt,30 if ui.large else 26,BLUE,d.hand,1,0,508.)
	label(ui,str(cursor+1),246,292,20,TEAL)
	ui.draw_set_transform(Vector2.ZERO)
	d.print_ink(ui,"↑ ↓   翻页       滚轮或左键   选一张       B / Esc   收好",mid+Vector2(0,418),22,milky,d.narrow,1,1)
