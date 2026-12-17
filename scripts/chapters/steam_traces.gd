extends RefCounted
# The two smaller panes belong to this one journey. No chapter number,
# separate route, preview or neighbouring notebook can supply missing lines.
const Shops=preload("res://scripts/play/shops.gd")
const Field=preload("res://scripts/play/field_play.gd")

static func entry(id,caption,ink,note):
	return {"id":id,"title":caption,"line":ink,"post":note}

static func read(r):
	var home=[]
	var desk=[]
	if r.has("field_dad"):
		home.append(entry("hill","山那边","远然|这一次我问了。爸，咱俩在山上烤山药蛋那年，你多大？他说，你现在多大？","我爸说，他那年跟我一般大。"))
	if r.get("field_loam",0)&Field.MARBLE:
		home.append(entry("marble","玻璃球","远然|窗台上，玻璃球从这头慢慢滚到那头。还是爷爷教我的法子，这窗台是斜的。","爷爷，还是朝你那头斜。"))
	if r.has("field_half"):
		if r.field_half=="him":
			home.append(entry("potato","烫手","远然|来以前爸爸给我剥了个土豆。眼多的那一面，他还是自己咬走。","土豆皮剥下来，能绕手指两圈。"))
		elif r.field_half=="her":
			home.append(entry("potato","半个","远然|我妹问我记不记得，回回带土豆给她，回回都只有半个。","下回给她带两个半个。"))
	if r.get("feast_lunch")=="note":
		home.append(entry("tin","铝饭盒","远然|后来有一回我姑真回来了。吃完饭，拿着那个铝饭盒，站在灶间问，你俩谁写的那个也。","我姑还没认出那个字。"))
	if r.get("tile_first")=="sister":
		home.append(entry("spoon","中间那勺","远然|妹妹还拿那只缺口的小勺。这回先给我舀了一勺。她说哥，我一直知道你也爱吃中间的。","我们俩没争，鸡蛋就凉了。"))
	if r.get("mill_share")=="two":
		home.append(entry("roller","搭把手","远然|我伸手去收柜子顶上的面板。没人喊三，我还在底下托了好一会儿。","数到三，一起把板儿放下。"))
	elif r.get("mill_share")=="kid":
		home.append(entry("roller","你要多长","远然|我妹来电话问，要长的还是短的。她说短的得自己切，压面机早就搬走了。","电话里，我要了一根长的。"))
	if r.has("fair_load"):
		home.append(entry("pole","两道","远然|后来我问过柱叔。那两根手指，是要我帮他把袖子往上卷两道。","一边卷两道。记住了。"))
	if r.has("town_delivery"):
		var quick=r.town_delivery=="ahead"
		home.append(entry("bun","三点出锅","远然|从门口跑到二楼，我手还圈着一个馒头那么大。" if quick else "远然|车库前头有人吆喝。我在二楼看了好一会儿。是个卖凉粉的。","热气从门底下往外跑。" if quick else "绕远一点。车库口卖凉粉。"))
	if r.get("grove_share")=="sis":
		home.append(entry("fruit","校服上拆的线","远然|我妹升了高中，叫我给她绣班号。她递来一截红线，末尾还系着一颗杏核。","我妹也念三班。"))
	if r.get("husk_to")=="home":
		home.append(entry("tin","玻璃底下","远然|奶奶把相框擦得透亮。看得见玻璃底下叠了三张纸，打头的是我爸那只笊篱。","三张拓片，奶奶轮着放。"))
	if r.has("porter_signed"):
		home.append(entry("pencil","登记簿","远然|后来我也去学校给人送过东西。笔一落到纸上，就去找那本子上的第七排。","还有半截铅笔，够签俩名。"))
	# He has to have heard her account. Merely saving the seat is not enough.
	if r.has("dorm_ticket") and r.has("gate_boat"):
		desk.append(entry("hoop","玻璃里的泡","远然|我往旁边挪了挪。两只篮筐，又合成了一只。","坐在这儿，真能看见两个。"))
	if r.get("creek_leaf")=="keep":
		desk.append(entry("book","下半本","远然|她给我画过一本小人书。最末一页，那人把龙袍一脱，洗了两下，晾在我家巷子里。","龙袍就晾在北巷。"))
	elif r.has("loft_page"):
		desk.append(entry("book","二楼半","远然|我把手指贴在玻璃上。那本小人书里，他在二楼半等到一盏灯亮。" if r.loft_page[1] else "远然|我翻了翻那本小人书。最中间的两个馒头，鼻尖碰着鼻尖，谁也不肯让路。","书里还欠她一段楼梯。"))
	if r.get("loft_exit")=="pair":
		desk.append(entry("stair","搬砖","远然|一块砖，从三楼到一楼，抬了二十多分钟。","那块砖，我抬的这头重。"))
	elif r.get("loft_exit")=="alone":
		desk.append(entry("pear","楼底下","远然|她在下面仰着脸，嘴一动，一团白气。第三回我才听清。再不下来，梨又冻上了。","回来得太慢，梨又上了冻。"))
	if r.get("patch_note")=="post":
		desk.append(entry("mail","一个抽屉","远然|妹妹暑假回家要了个抽屉，专放小满寄来的信。我的那几封她说算了，给我本书夹夹吧。","你俩给我留半个抽屉吧。"))
	elif r.has("patch_knot"):
		desk.append(entry("knot","打个结","远然|村里刷了一回桥。我以为线早没了。上回一摸，油漆底下还硌着个结。","桥刷成了蓝的。"))
	elif r.has("patch_note"):
		desk.append(entry("knot","手绢","远然|手绢还在老摄像机底下垫着。那天顾着往坡上走，两根线谁都没系。","手绢还在我这儿。"))
	if r.has("town_cake"):
		desk.append(entry("moon","饼盒",Shops.LATER[r.town_cake],"盒盖有点儿歪，别使劲盖。"))
	if r.get("husk_to")=="her":
		desk.append(entry("seed","桃罐头","远然|她搬家那天两盆花没请我抬。照片里，黄桃罐头坐在她妈自行车的大梁上。","两盆花一块儿坐了回车。"))
	if r.has("fair_spots"):
		desk.append(entry("sun","过会","远然|教室里一桌子的小圆点儿。我朝上摊开手，等风把它们吹到我手里。","太阳从指头缝里落下去了。"))
	if r.get("grove_share")=="ours":
		desk.append(entry("fruit","掰开的杏","远然|她挑剩下那半边儿杏烂了个眼儿。那年我吃杏，回回把果肉先翻过来看。","我也学会挑杏了。"))
	if r.get("grove_water")==7:
		desk.append(entry("mug","九十九","远然|前些天在桥头碰见吴姨。我走慢点儿，跟在她后头。走到门口，一百六十二步。","桥头到家，一百六十二步。"))
	if r.has("bean_song"):
		var short=r.get("bean_call")=="name"
		desk.append(entry("leaf","第一声","远然|我学她含一片叶子吹哨。隔壁有人搭了句腔，秋兰，早饭好了？" if short else "远然|那五片叶子叫什么，我后来问小满。她比划了一下。能吹的，和不能吹的。","有一片，怎么也吹不响。"))
	if home.is_empty() and desk.is_empty():return []
	if home.is_empty():
		home.append(entry("pencil","窗台","远然|我爸的名字一共没几画。小时候拿手指头蘸了水，写完一个字，前一个就干了。","远万平。写快点儿。"))
	if desk.is_empty():
		desk.append(entry("pencil","铅笔","远然|同桌拿刀削铅笔，我坐旁边收刨花。长的卷起来，正好套在小拇指上。","记得还我那个铅笔刨。"))
	return [home,desk]

static func valid(r):
	if not r.has("sill_pair"):return true
	var names=r.sill_pair
	if not names is Array or names.size()!=2:return false
	var options=read(r)
	for side in 2:
		if options.is_empty() or not names[side] is String or not options[side].any(func(row):return row.id==names[side]):return false
	return true
