extends RefCounted
# One field sketch of the *current* walk. It shares the verb list and the
# world coordinates of the viewfinder. Nothing on this page starts a cut.
const Things=preload("res://scripts/play/things.gd")
const Hatch=preload("res://scripts/ui/doodles.gd")
const PLACE=preload("res://scripts/chapters/atlas_data.gd").PLACE
const Gold=Color("ffdaa0")
const Sage=Color("b6c9c2")
const Chalk=Color("e5e4d9")
const White=Color("fff5db")
const Wall=Color("a6bfb7ae")
const Graphite=Color("abc6c050")
const Back=Color("122327")
const Fog=Color("a8c2c497")
const LEFT=Rect2(45,190,777,431)
const BIND=Rect2(898,580,533,92)
const ITEM=Rect2(875,493,527,81)
const LIMIT=7
const TITLES={
	"grove_latch":"杏树后的铁门","grove_coat":"树杈上的校服","grove_crate":"食堂的筐","grove_slab":"弹杏核的石台","grove_cut":"树上的字","grove_path":"三只耳朵的兔子","grove_chair":"妹妹的摊儿","grove_cup":"接水的缸子","grove_bell":"蓝棚里的风铃","grove_sign":"第三垄","grove_exit":"从原路回院子",
	"peachyard":"掩门","peach_notice":"六号","peach_curtain":"棉门帘","peach_mug":"白线缠的缸子","peach_jar":"玻璃瓶","peach_bowls":"两碗桃","peach_wash":"短袖衫","peach_well":"水池","peach_rope":"灯绳","peach_album":"相册","peach_bike":"自行车","peach_case":"小木箱","peach_seed":"西红柿","peach_pole":"那串葡萄",
	"studio":"摄像机包","photo_form":"收片单","photo_negative":"底片袋","photo_film":"风扇","photo_date":"挂历","photo_sack":"小满的书包","photo_mirror":"梳子","photo_potato":"山药蛋","photo_wall":"空相框","photo_camera":"三脚架","photo_strip":"白大褂","photo_head":"放大机","photo_clock":"秒针","photo_drain":"水龙头","photo_tray":"显影盘","photo_clip":"木夹子","photo_shelf":"信封",
	"moonoven":"姑父的车","batch_phone":"饭盒","batch_ledger":"新贴纸","batch_hook":"招牌","batch_crumb":"五仁","batch_two":"暖壶","batch_towel":"占座","batch_stamps":"木模","batch_dough":"面团","batch_turn":"烤盘","batch_seeds":"五样","batch_pump":"铁模","batch_ticket":"领条","batch_team":"十六号","batch_weight":"小秤","batch_wrapping":"油纸","batch_flour":"面袋","batch_tins":"糖渣",
	"halfstorey":"绿自行车","loft_pear":"搪瓷盆","loft_case":"画夹","loft_bed":"小票","loft_two":"晾衣绳","loft_fan":"电扇","loft_tower":"窗口","loft_spoon":"小勺","loft_strip":"身高刻度","loft_book":"小人书","loft_sill":"花盆","loft_sign":"楼层牌","loft_meter":"电表","loft_hook":"拖鞋","loft_bun":"竹篮","loft_roof":"矮屋顶","loft_mail":"信箱","loft_yard_bake":"屉笼","loft_yard_door":"车库",
	"gatehouse":"上楼","porter_pegs":"七只手套","porter_yarn":"毛线绞","porter_girl":"陈小满","porter_log":"家长登记簿","porter_cubby":"信格","porter_gift":"烤红薯","porter_phone":"电话机","porter_steps":"窗户","porter_pump":"打气筒","porter_boot":"旧棉鞋","porter_stove":"炉火","porter_clock":"挂钟","porter_satchel":"长凳","porter_box":"回执箱","porter_card":"日历",
	"midnight":"躺到炕上","feast_out":"回院里","feast_treat":"八格糖盘","feast_bowl":"第三锅饺子","feast_leave":"铝饭盒","feast_ring":"挂好听筒","feast_glass":"窗花","feast_stool":"扣着的碗","feast_shell":"瓜子皮","feast_news":"电视晚会","feast_drink":"举杯","feast_fire":"灶台",
	"mill_press":"摇压面机","mill_pool":"水里的逗号","mill_bar":"辘轳","mill_feed":"小米罐子","mill_straw":"草窝里的鸡蛋","mill_halter":"马嚼子","mill_squash":"南瓜底下","mill_tag":"谁家的面","mill_towel":"干毛巾","mill_cup":"凉白开","mill_flour":"比一比手指",
	"terminal":"十七号机","send_17":"演示键","lab_retry":"再走那两条路","lab_shoes":"丢下的鞋套","lab_clock":"不走的挂钟","lab_leaf":"窗台的槐叶","lab_log":"上机簿","lab_print":"打印机","lab_names":"另一台电脑",
	"take_watch":"慢下来的钟","watchdesk":"两只摆","clock_door":"珠帘","clock_cards":"交接班","clock_school":"县中绿钟","clock_other":"另一扇窗","clock_tag":"红头绳","clock_radio":"收音机","clock_rack":"手表","clock_then":"红针",
	"noontable":"门边小黑板","sit_four":"两张矮桌","counting":"红算珠","stitching":"脚踏缝纫机","reopen":"签到本",
	"shift_book":"值班表","seam_today":"桌边的布兜","fifth_bowl":"第五只碗","latch":"松动的窗扇","little_apron":"小围裙",
	"seatglass":"车窗    还有一个空座","stop":"下车铃","alight":"后门","bus":"有人改过的时刻表","notice":"校门口的通知",
	"westdoor":"西楼的蓝纸通知","pinhole":"黑板报上的针眼","relay":"接力棒","lanyard":"一根挂绳",
	"sheet":"成绩单","seat":"夹在书下的纸条","girl":"小满","clock":"挂钟","board":"黑板报","glass":"窗户","door":"前门","return":"前门",
	"study":"小满对面的画架","extension":"绿电话","slip":"桌上的便签","tin":"铁盒","father":"等在车棚的人",
	"invite":"栏杆边的小满","jar_light":"手电和玻璃瓶","theatre":"床单后面的电影","griddle":"左边窗口","millet":"右边窗口","tofu":"中间窗口",
	"parcel_shop":"杂货店","clinic":"卫生所","river_rail":"小铁桥","carved":"刻过字的砖头","apricot":"坡下的路标",
	"tile_bowl":"蒸蛋碗","tile_crock":"缸底","tile_tv":"电视机","tile_fan":"摇头扇","tile_jar":"酱菜瓶子","tile_bed":"炕上的凉席",
	"tile_seeds":"南瓜籽","tile_noodles":"纸箱","tile_clock":"挂历","tile_hat":"草帽","tile_elbow":"炉筒子",
	"patch_glory":"牵牛花","patch_crate":"黄黄的窝","patch_stable":"五岁的马圈","patch_sack":"旧面口袋","patch_vine":"黄瓜架","patch_tomatoes":"西红柿","patch_cabbage":"卷心菜",
	"patch_tins":"土电话","patch_basket":"柳条篮子","patch_current":"水边的篱笆","patch_knot":"桥栏上的线",
	"northyard":"进堂屋","yardmeal":"回屋守岁","yard_again":"回院里","yard_gate":"门上的对联","yard_pot":"糨糊锅","yard_mittens":"冻手套",
	"yard_man":"堆雪人","yard_play":"打雪仗","yard_coal":"搭旺火","yard_shovel":"铁锹","yard_roof":"冰溜子","yard_tree":"杏树","yard_grandpa":"量个头",
	"yard_cob":"黄棋子","yard_stew":"大烩菜","yard_juice":"沙棘汁","yard_bright":"烘手","yard_shadow":"爷爷背上","yard_number":"门牌","yard_supper":"屋里说话声","yard_spark":"电光棒",
	"snowcut":"剪子和红纸","nightline":"窗台下的电话","firelight":"门上的福字","eve_glass":"堂屋的窗户","eve_tv":"电视天线",
	"eve_clock":"撕页日历","eve_dinner":"盖帘","eve_glue":"铁锅","eve_envelope":"奶奶的枕头","eve_sweet":"糖盘","summer_window":"窗花",
	"shade_deck":"躺椅上的半副牌","shade_cards":"抽对儿","shade_switch":"电灯拉绳","shade_radio":"收音机","shade_husk":"一把瓜子","shade_bean":"炒大豆","shade_tile":"挂历","shade_grain":"纸箱子","shade_water":"水桶里的夜空","shade_wind":"蒲扇","shade_doze":"折起来的报纸","shade_cot":"凉床上看天","shade_mat":"苇席上的线","shade_exit":"推门回到下午",
	"homebus":"回县城的班车","husk_bench":"长凳上的三样东西","husk_seeds":"葵花盘","husk_pipe":"黑烟囱","husk_grate":"八宝粥","husk_sheet":"旧报纸","husk_dial":"拨盘电话","husk_heads":"向日葵","husk_step":"门口","husk_crate":"一筐杏","husk_ledge":"桥下的石头",
	"oldfair":"红提篮","fair_rope":"半截绳","fair_hang":"桥沿儿","fair_sugar":"罐头","fair_buns":"馍馍","fair_red":"黄布条","fair_shoes":"布鞋","fair_cane":"拐棍","fair_kite":"风筝","fair_pole":"扁担","fair_gate":"灯笼","fair_sand":"沙鼎","fair_tree":"树杈","fair_light":"盒盖","fair_millet":"小米","fair_seat":"垫子",
	"backhill":"爸爸的外套","field_furrow":"土豆秧","field_coals":"灰堆","field_berry":"沙棘","field_shoe":"一只凉鞋","field_corn":"玉米秆","field_bag":"麻袋","field_cycle":"旧自行车","field_dad":"爸爸","field_paper":"纸包","field_cup":"壶盖","field_hamlet":"哪家是我家",
	"field_gap":"墙上的豁口","field_wind":"风过山坡","field_roofs":"看一眼山下","field_moss":"绿苔","field_glass":"玻璃杯","field_fruit":"爸爸的橘子","field_bough":"老树",
	"south_shutter":"蓝卷帘门","south_times":"出锅时辰","south_stamp":"粮袋上的戳","south_wall":"门洞里半张纸","south_buns":"笼屉","south_rabbit":"面兔子","south_flour":"白面袋","south_bench":"后门的木凳",
	"south_tree":"老槐树","south_chalk":"粉笔房子","south_basket":"楼上放下来的篮子","south_basin":"水泥池","south_bike":"旧后架","south_pocket":"窗沿上的粉笔",
	"town_alarm":"红闹钟","beanmorning":"红毯子","bean_sandal":"床底的凉鞋","bean_lesson":"暑假作业","bean_calendar":"谁的生日","bean_towel":"毛巾上的字","bean_lid":"黑缸里头","bean_cloth":"纱布的印子","bean_watch":"小红钟","bean_rock":"压豆腐的石头","bean_heat":"师傅的勺子","bean_drip":"那滴豆浆","bean_pouch":"绿书包","bean_basin":"第一张豆皮","bean_songbook":"吹树叶","bean_tape":"旧晚报","bean_box":"竹筐","bean_stem":"车条",
	"town_sandal":"长凳下的凉鞋","creek_gran":"门牌下喊奶奶","waterlane":"回诊所","creek_brick":"一块方砖","creek_feed":"一把菜叶","creek_blue":"蓝床单","creek_earth":"土坷垃房","creek_fish":"青石缝","creek_leafboat":"三块石头","creek_pump":"压水井","creek_linen":"洗衣盆","creek_white":"树下的白狗","creek_bell":"铃铛","creek_trees":"树梢","creek_hill":"上山的台阶",
	"longstreet":"回去的三轮","town_bowl":"青花碗","town_vat":"盛豆腐的大缸","town_steam":"灶台","town_bench":"小板凳","town_mould":"饼模","town_oven":"烤炉","town_tray":"铁皮盘","town_board":"星期三休息","town_doctor":"老大夫","town_cactus":"仙人掌","town_crate":"泡沫箱","town_drawers":"药柜","town_wait":"长条凳","town_flags":"旧锦旗",
	"village":"十二号院的木门","hill":"坡顶的长凳","screen_door":"纱门","incense":"山上的庙","noon_bus":"来时候的车站",
	"pass_backwards":"隔壁那张成绩条","dub":"琴键","dub_gate":"音像店的门","proof":"等着发下来的卷子","bags":"楼梯口的桌子",
	"tapglass":"有人敲了两下","swipe":"铁皮打卡钟","walkout":"下楼的门","monday":"以前的座位","blink":"做操的音乐",
	"exit":"前门","window":"第三间的窗户","jug":"水壶","bedfoot":"床脚","stand":"还拍子的地方","folding":"志愿表",
	"erase":"黑板擦","soda":"小卖部的窗口","books":"旧书摊","duty":"后黑板上的征文","newmate":"新来的同桌","rank":"座次表",
	"sendoff":"车门","pack_bag":"行李箱","weigh":"邮秤","mailbox":"绿邮筒","teastall":"茶叶蛋摊","coach_seat":"椅背留言","coach_notice":"价目表",
	"rain_join":"第四把伞","eaves":"红伞","rain_sign":"借伞本","rain_shelf":"失物","rain_desk":"值班室","rain_home":"回楼上",
	"lastdesk":"剩下的那张桌子","lastglass":"老窗户","camera":"王杰的相机","raincheck":"放伞的地方","blackrag":"最后一块值日布"}
var slots=[]
var selected=0
var first=0
var anchor=Vector2.ZERO
var angle=.0
var ink_scale=1.
var origin=Vector2.ZERO
var bound=Rect2()
var fixed=Vector2.ZERO
var direction=Vector2.ZERO
var tail=[]
var lines=[]
var shapes=[]
var small=[]
var room_name=""
var day=""
var quiet=false
var active=false
var last_mouse=Vector2(-100,-100)

# Separate the overlapping landings on paper. Markers retain their real
# world point for the in-game path, even when a different floor is pinned.
var stairwell=false
const PLAN_X=[0.,11.87,21.26]

func floor_no(p,feet):
	if feet:
		if p.y>=4.469:return 0
		if p.y>1.491:return 1
		return 2
	if p.y>4.966:return 0
	if p.y>2.939:return 1
	return 2

func stair_plan(g):
	anchor=Vector2(g.loft.P.x,.0)
	room_name="家属院    "+["一楼","一楼半","二楼","二楼半","三楼","三〇二","院里"][g.loft.land.grade]
	paper(-3.9,-7.217,33.031,20.677)
	for j in 3:
		var x=PLAN_X[j]
		box(x,.195,4.03,9.157,Wall,.053)
		for k in 11:
			for i in [-1,1]:
				if (j==0 and i==1) or (j==2 and i==-1):continue
				stroke(x+i*.12,-1.32+k*.266,x+i*1.938,-1.32+k*.266,Fog,1.316)
		stroke(x,-1.43,x,1.44,Wall,2.977)
		stroke(x-1.336,-4.416,x+1.385,-4.416,Sage,3.282)
		text(["三楼","二楼","一楼"][j],x,-6.899)
		stroke(x-2.02,2.82,x-2.02,3.64,Back,4.18)
		stroke(x+2.02,2.82,x+2.02,3.64,Back,4.18)
		var l=x-1.
		if j<2:
			stroke(l,-.828,l,.869,Gold,1.568)
			for s in [-1,1]:stroke(l,-.87,l+.214*s,-.49,Gold,1.56)
		if j>0:
			l=x+1.
			stroke(l,.825,l,-.869,Gold,1.568)
			for s in [-1,1]:stroke(l,.87,l+.214*s,.49,Gold,1.56)
	# Windows between floors.
	box(-.654,-3.89,1.558,.527,Wall,.137)
	box(1.37,-3.58,.63,.741,Graphite,.281)
	box(5.185,1.501,6.29,6.736,Wall,.084)
	stroke(2.038,2.836,2.038,3.596,Back,4.36)
	stroke(3.046,-1.889,5.08,-1.889,Sage,3.281)
	box(4.,-1.477,2.04,.663,Fog,.17)
	box(3.402,4.201,1.962,.982,Graphite,.236)
	box(7.743,3.16,.693,2.18,Fog,.162)
	box(6.842,-.508,1.22,.513,Wall,.132)
	text("窗",4.814,-2.941)
	text("二楼半",3.363,-4.093)
	text("姥姥家",5.652,2.362)
	stroke(PLAN_X[2]-.89,4.78,PLAN_X[2]+.89,4.78,Back,4.66)
	box(PLAN_X[2],6.421,1.753,3.27,Fog,.112)
	box(PLAN_X[2],10.531,12.832,4.69,Wall,.071)
	box(PLAN_X[2]+2.931,9.531,2.021,.51,Wall,.127)
	box(PLAN_X[2]-2.87,8.977,1.571,.894,Fog,.14)
	text("门洞",PLAN_X[2],6.76)
	text("一楼半",PLAN_X[2]+4.45,-3.686)
	text("车库",PLAN_X[2]+4.47,6.712)
	text("院里",PLAN_X[2],11.63)
	for pair in [[1.76,-2.701,10.632,-2.766],[13.153,-3.354,19.61,-3.281]]:
		for i in 9:
			var x=lerpf(pair[0],pair[2],i*.111)
			stroke(x,pair[1],x+.337,pair[3],Graphite,1.254)
		stroke(pair[2]-.41,pair[3]-.323,pair[2],pair[3],Fog,1.42)
		stroke(pair[2]-.41,pair[3]+.323,pair[2],pair[3],Fog,1.42)

func flat(point,feet=false):
	var xy=Vector2(point.x,point.z)-anchor
	if stairwell:xy.x+=PLAN_X[floor_no(point,feet)]
	return xy

func world(p):
	return origin+p.rotated(angle)*ink_scale

func stroke(x,z,v,w,c=Wall,size=1.38):
	lines.append([Vector2(x,z),Vector2(v,w),c,size])

func box(x,z,w,h,ink=Graphite,fill=.0):
	shapes.append([Rect2(x-w*.5,z-h*.5,w,h),ink,fill])

func text(s,x,z):
	small.append([s,Vector2(x,z)])

func paper(x,z,w,h,rot=.0):
	angle=rot
	bound=Rect2(x,z,w,h)

func draw_room(g,bare):
	paper(-4.32,-5.16,10.04,10.41)
	box(0,0,8.07,9.795,Wall)
	for side in [-1,1]:
		stroke(-1.9,4.84*side,1.91,4.84*side,Wall,4.57)
		for i in [1,2,3]:
			var p=(i-2)*3.
			stroke(3.824*side,p-1.,3.824*side,p+1.,Fog,2.96)
	# Classroom layout comes from the same transforms as the seats and mark slips.
	for i in g.term.seats.size():
		if bare and i not in [16,17]:continue
		var q=g.term.seats[i].origin
		box(q.x,q.z,.603,.432,Graphite,.09)
		stroke(q.x-.158,q.z+.417,q.x+.176,q.z+.417,Graphite,1.64)
	if not bare:
		box(.06,-3.97,1.59,.57,Wall,.16)
		box(4.91,0,1.77,9.76,Graphite)
		for i in [-1,1]:stroke(4.01,4.42*i,4.01,3.36*i,Color("182528"),4.)
		text("走 廊",6.93,2.8)
	# Three window ledges, the pot plants, and a crooked broom at the back.
	for j in range(3):
		var z=j*3.-2.58
		box(-3.698,z,.283,1.41,Graphite,.092)
		var x=-4.39
		stroke(x-.201,z,x-.282,z+.36,Wall)
		stroke(x-.206,z,x+.239,z+.051,Wall)
		stroke(x+.218,z+.049,x+.183,z+.363,Wall)
		stroke(x-.282,z+.36,x+.183,z+.363,Wall)
		stroke(x,z+.014,x-.35,z-.33,Wall)
		stroke(x,z+.014,x+.028,z-.454,Wall)
		stroke(x,z-.021,x+.24,z-.224,Wall)
	if not bare:
		for j in 3:stroke(-3.71+.084*j,4.66,-3.56+j*.08,3.891,Fog,1.792)
		stroke(-3.491,4.07,-3.261,3.491)
	text("窗", -5.22,-1.92)
	text("黑 板", -5.53,-4.45)

func room_plan(g):
	anchor=Vector2.ZERO
	var phase=Things.day(g)
	stairwell=phase=="halfstorey"
	for label in PLACE:
		if phase in label[0].split(" "):
			day=preload("res://scripts/chapters/atlas_data.gd").when(label[1],g.read)
			room_name=label[2]
			break
	quiet=phase in Things.FEVER
	match phase:
		"west":
			day="课间十分钟"
			room_name="西楼    雨廊"
			anchor=Vector2(g.west.CENTER.x,g.west.CENTER.z)
			paper(-16.62,-10.52,33.24,21.44)
			box(0,.1,32.37,21.,Wall)
			for i in [-1,0,1]:
				var x=10.8*i
				box(x,-6.226,10.656,8.82,Wall)
				stroke(x-1.3,-1.871,x+1.3,-1.871,Back,4.6)
				text(["阅览室","广播站","暗房"][i+1],x,-9.153)
				box(x,-6.56,4.,1.67,Graphite,.21)
			box(10.8,6.721,1.51,2.74,Wall,.124)
			box(-10.7,5.17,4.484,1.836,Wall,.096)
			stroke(-16.07,2.57,16.07,2.57)
			stroke(-1.16,10.58,1.15,10.58,Back,4.23)
			text("雨棚",3.056,8.63)
		"stop","alight":
			anchor=Vector2(100,3.77)
			room_name="七路车厢"
			paper(-5.62,-2.05,11.27,4.479)
			box(0,0,10.448,2.487,Wall,.04)
			for i in 11:
				var x=-3.769+i*.833
				stroke(x-.37,1.15,x+.36,1.15,Fog,3.3)
				for s in [-1,1]:
					if s==-1 and (i in [4,5,6,7]):continue
					box(x,.814*s,.49,.55,Graphite,.125)
					stroke(x+.23,.538*s,x+.23,1.09*s)
			stroke(.48,-1.25,1.82,-1.25,Back,6.4)
			text("司机",-4.67,-.74)
			text("县中站",1.11,-1.93)
		"bus","notice","ride","snack","camera","goodbye":
			anchor=Vector2(100,0)
			paper(-7.5,-6.,15.,10.1)
			stroke(-7.5,-4.81,-1.8,-4.81)
			stroke(1.71,-4.81,7.5,-4.81)
			for i in [-1,1]:box(i*1.848,-4.75,.57,.62,Wall,.251)
			box(-3.2,-1.634,3.48,1.297,Wall,.078)
			stroke(-7.5,-.95,7.5,-.95,Graphite)
			for i in 11:stroke(i*1.42-7.,2.82,i*1.42-6.281,2.82,Graphite,2.4)
			text("东 门",0.,-5.31)
			text("车 棚",-3.517,-2.985)
			if phase in ["camera","goodbye"]:text("旧书摊",1.569,-2.025)
		"father","saddle","gate":
			anchor=Vector2(30,0)
			paper(-6.,-8.,12.,13.)
			box(0,0,10.17,14.,Graphite)
			box(3.65,.1,2.927,7.13,Wall,.041)
			text("车 棚",3.55,-4.891)
			text("校 门",-2.492,-6.936)
			for i in 8:stroke(2.984,i*.764-2.616,4.628,i*.764-2.616,Graphite,2.761)
		"slip","extension":
			anchor=Vector2(260.,0.)
			paper(-4.47,-3.2,8.94,6.4)
			box(0.,0.,8.68,5.956,Wall)
			for i in [-1.,1.]:
				box(1.701*i,-1.26,2.041,.838,Wall,.1)
				box(1.701*i,-2.176,.561,.561)
			text("年级组",.0,1.69)
		"breakfast":
			anchor=Vector2(g.meal.CENTER.x,.0)
			paper(-10.,-6.55,20.,16.68)
			box(0,1.759,19.41,15.743,Wall)
			for x in [-5.63,.1,5.71]:
				box(x,-5.84,4.,.59,Wall,.23)
			for v in g.meal.SEATS:
				box(v.x,v.z,2.982,1.09,Wall,.13)
				for i in [-1,1]:
					stroke(v.x-1.16,v.z+i*.977,v.x+1.16,v.z+i*.977,Graphite,3.)
			text("窗口",.11,-3.47)
			text("回 班",7.019,-.899)
		"palace","paper","study","racks":
			anchor=Vector2(220.,-29.)
			paper(-8.,-7.,16.,16.)
			box(0.,-1.79,12.,9.9,Wall)
			stroke(-1.251,3.159,1.201,3.159,Back,4.111)
			stroke(-7.,7.,7.,7.)
			box(4.94,-1.59,1.,2.31,Wall,.136)
			box(3.07,3.711,3.12,1.29)
			text("画 室",0.,-5.5)
			text("坡 道",-4.6,6.31)
		"dub","dub_gate":
			anchor=Vector2(g.booth.HERE.x,.0)
			paper(-3.56,-3.7,7.12,7.37)
			box(0.,0.,6.6,6.838,Wall)
			stroke(-.29,3.41,1.114,3.41,Back,4.9)
			box(0.,-1.456,3.67,.783,Wall,.15)
			for s in [-1.,1.]:
				box(s*2.842,.0,.583,4.6,Wall,.07)
				for i in 6:stroke(2.6*s,-1.89+.77*i,3.08*s,-1.89+.77*i,Graphite)
			text("后 街",1.84,3.018)
		"soda","caps","player","satchel","answer":
			anchor=Vector2(310.,0.)
			paper(-9.,-9.,18.,17.)
			box(-.38,-1.48,7.73,4.5,Wall,.091)
			for j in [-1,1]:
				stroke(-3.61,j*1.62-1.481,2.98,j*1.62-1.481,Wall,4.8)
			box(5.84,5.99,4.74,3.119,Wall,.085)
			text("长 亭",-.321,-4.95)
			text("操 场",-5.39,5.282)
		"bags","swipe","walkout":
			anchor=Vector2(g.night.HERE.x,0)
			paper(-4.,-11.97,8.,24.14,PI*.5)
			box(0,.0,4.,22.789,Wall,.04)
			for i in 9:
				stroke(1.864,-10.88+i*2.49,1.864,-9.02+i*2.49,Wall,2.98)
				if i%2:stroke(-2.08,-10.41+i*2.49,-2.08,-9.21+i*2.49,Back,5.92)
			box(.0,-10.134,2.31,.76,Wall,.09)
			text("楼 梯",-3.,10.348)
			text("窗",3.03,.0)
		"stand":
			anchor=Vector2(g.pe.P.x,g.pe.P.z)
			paper(-10.,-4.,20.,10.68)
			for j in 4:stroke(-9.,.56+j*1.244,9.,.56+j*1.244,Wall,1.08)
			for j in 3:stroke(-9.75,-2.9+j*.53,9.75,-2.9+j*.53,Graphite)
			for s in [-1,1]:stroke(s*2.36,.48,s*2.36,4.26)
			text("跑 道",.0,-2.425)
			text("还拍子",1.89,5.39)
		"peachyard":
			anchor=Vector2(g.peach.P.x,.0)
			room_name="后巷六号    小满家"
			paper(-7.62,-5.86,15.49,13.892)
			box(.0,.224,9.788,8.756,Wall)
			stroke(-1.13,4.605,1.142,4.605,Back,5.4)
			for x in [-1.22,1.22]:
				stroke(x,4.622,1.1*x,3.74,Wall,2.411)
			stroke(-7.261,4.61,-4.85,4.61,Wall,2.6)
			stroke(4.844,4.61,7.311,4.61,Wall,2.6)
			stroke(-7.41,7.56,7.555,7.56,Graphite,1.7)
			for a in [[1.674,-.781,1.771,1.128],[2.097,.376,1.104,.353],[1.211,-1.829,.671,.33],
					[.326,-.991,.38,.749],[-2.136,2.957,.566,.389],[-3.374,2.526,.534,1.73],[-2.073,-3.831,1.306,.825],
					[-3.735,-2.697,1.221,.96],[3.917,2.931,.96,1.422]]:
				box(a[0],a[1],a[2],a[3],Graphite,.221)
			for j in range(9):stroke(.626,-2.91+.62*j,4.232,-2.94+.62*j,Color(Graphite,.457),.968)
			for x in [.655,2.331,4.273]:stroke(x,-3.,x,2.101,Color(Graphite,.627),1.731)
			stroke(-4.427,-2.88,-3.838,2.226,Graphite,1.33)
			text("小满家",-.203,-4.632)
			text("葡萄架",2.381,1.762)
			text("晾衣绳",-5.681,.457)
			text("门",.0,4.884)
			text("后     巷",-.1,7.053)
		"studio":
			anchor=Vector2(g.studio.P.x,.0)
			room_name="向阳    照相馆"
			paper(-5.948,-5.432,12.,10.871)
			box(.07,.034,10.85,9.145,Wall)
			stroke(-.462,4.614,1.156,4.614,Back,5.1)
			stroke(1.525,-4.55,1.525,1.047,Wall,3.)
			stroke(1.524,1.047,3.97,1.047,Wall,3.)
			stroke(4.934,1.047,5.507,1.047,Wall,3.)
			stroke(3.212,-.394,5.498,-.394,Wall,3.)
			for a in [[-3.327,2.21,.956,3.952],[-4.893,2.169,.757,4.196],[-1.046,-3.286,2.427,1.607],
					[-1.048,-.629,.523,.758],[-4.358,-3.211,1.041,.724],[5.093,2.647,.774,1.603],
					[3.424,4.096,2.729,.73],[3.513,-4.015,3.979,1.101],[5.27,-2.166,.268,2.93]]:
				box(a[0],a[1],a[2],a[3],Graphite,.156)
			for side in [1.,-1.]:
				stroke(-1.048+.279*side,-1.067,-1.048+.678*side,-2.136,Graphite,1.574)
			text("蓝　布",-1.042,-3.587)
			text("暗　房",2.842,-1.891)
			text("还机子",-4.157,4.83)
			text("门",.358,4.651)
		"moonoven":
			anchor=Vector2(g.batch.P.x,.0)
			room_name="八月十四    月饼铺"
			paper(-6.63,-7.13,13.92,14.02)
			stroke(-6.3,.0,-1.036,.0,Wall,3.)
			stroke(1.,.0,6.641,.0,Wall,3.)
			for edge in [-2.735,4.576]:stroke(edge,.0,edge,-6.588,Wall,3.)
			stroke(-2.735,-6.588,4.576,-6.588,Wall,3.)
			for a in [[-1.1,-5.362,2.354,1.934],[.948,-5.565,1.575,1.42],[3.093,-5.824,2.492,1.527],
				[3.349,-2.632,2.121,1.36],[-2.049,-2.628,1.128,2.341],[3.25,-.761,2.365,.807],
				[2.644,.856,2.058,1.211],[-2.079,.411,1.558,.572],[4.922,4.218,2.144,1.448]]:
				box(a[0],a[1],a[2],a[3],Graphite,.16)
			text("炉",-.971,-5.886)
			text("门",.0,.211)
			text("镇    上",-4.56,4.808)
			stroke(-5.973,5.661,6.41,5.661,Graphite,1.491)
		"halfstorey":stair_plan(g)
		"dorm":
			anchor=Vector2(g.dorm.HERE.x,.0)
			paper(-2.934,-3.94,5.868,8.)
			box(.0,.0,5.12,7.64,Wall)
			for s in [-1,1]:
				for j in 3:
					box(s*1.873,j*2.06-2.113,1.08,1.965,Wall,.08)
					box(s*1.87,j*2.06-2.741,.722,.397,Graphite,.2)
			stroke(-.91,-3.74,.914,-3.74,Wall,4.16)
			text("窗",.008,-3.291)
		"terminal","send_17":
			var lab=preload("res://scripts/world/terminal_room.gd")
			anchor=Vector2(lab.HERE.x,lab.HERE.z)
			paper(-5.33,-5.91,10.66,11.82)
			box(0.,0.,10.08,11.36,Wall)
			text("黑 板",.0,-5.379)
			box(.0,-4.671,3.83,.918,Graphite,.16)
			text("鞋 架",-.279,5.267)
			box(2.6,5.214,2.73,.518,Wall,.11)
			box(-2.6,5.214,2.73,.518,Wall,.11)
			for r in lab.LINE:
				for s in [-1.,1.]:
					var x=s*2.278
					box(x,r+.035,3.811,.97,Graphite,.08)
					for k in [-1,0,1]:
						var mid=x+1.267*k
						box(mid,r,.5,.332,Wall,.275)
						for j in [-1.,1.]:box(mid+j*.242,r+.671,.338,.344,Fog,.09)
			stroke(-4.996,-5.031,-4.996,5.113,Fog,3.)
			stroke(-4.096,-2.143,-1.037,-2.143,Wall,1.37)
			text("17",2.27,1.98)
		"sendoff","mailbox":
			anchor=Vector2(g.station.P.x,.0)
			paper(-10.26,-5.191,19.591,12.459)
			box(-.635,1.806,17.665,8.422,Wall)
			for x in [-7.824,-1.673,4.26,8.18]:
				for z in [-.933,5.351]:box(x,z,.437,.437,Graphite,.362)
			for x in [-5.479,1.988]:box(x,5.553,2.484,.568,Graphite,.19)
			box(.683,.0,2.377,1.256,Graphite,.248)
			box(-5.153,.324,3.784,3.492,Graphite,.234)
			box(-2.739,1.444,.709,.693,Graphite,.212)
			box(5.375,2.76,1.466,1.45,Graphite,.274)
			if g.station.early:box(.963,-4.32,9.649,1.222,Graphite,.25)
			text("二 号 站 台",-.259,-3.06)
			text("候 车 室",-1.26,6.607)
			text("邮 政",-5.15,-.657)
		"eaves":
			anchor=Vector2(g.drizzle.P.x,.0)
			paper(-5.622,-.822,11.244,8.112)
			box(.0,3.33,9.89,6.181,Wall)
			for s in [-1.,1.]:
				box(s*3.661,2.99,2.244,1.392,Graphite,.158)
				box(s*2.688,.454,.57,.66,Graphite,.326)
				stroke(s*2.098,.407,s*2.098,-.27,Fog,2.)
			box(-1.24,.898,.873,.539,Graphite,.252)
			box(1.48,1.18,1.593,.466,Graphite,.179)
			text("收 发 室",1.99,-.328)
			text("东 门",-1.67,-.328)
			text("楼 梯",1.986,5.685)
		"watchdesk":
			anchor=Vector2(g.clocks.HERE.x,.0)
			paper(-3.566,-3.335,7.132,6.648)
			box(.0,.0,6.26,5.752,Wall)
			box(0.,-1.108,3.09,1.108,Graphite,.131)
			for i in [-1.,1.]:box(.303*i,-1.127,.476,.373,Wall,.146)
			box(-2.824,-.13,.65,3.8,Graphite,.137)
			box(-.651,2.669,5.116,.528,Wall,.102)
			stroke(-2.572,-2.55,2.556,-2.55,Fog,2.)
			for j in range(8):box((j-3.5)*.621,-2.594,.403,.307,Graphite,.182)
			text("旧 菜 站",.82,3.069)
			text("柜 台",-1.67,2.631)
		"noontable","reopen":
			anchor=Vector2(g.market.P.x,0.)
			paper(-4.33,-3.89,8.66,7.841)
			box(.0,.06,7.826,6.407,Wall)
			for z in [-1.15,.45]:box(.0,z,2.18,.694,Graphite,.171)
			for i in g.read.get("noon_seats",g.market.Work.START):
				var chair=g.market.Shop.perch(i)
				box(chair.x,chair.z,.37,.293,Sage,.231)
			box(-2.448,-2.184,1.522,.639,Graphite,.219)
			box(3.49,-.371,.696,2.121,Graphite,.219)
			box(-2.431,2.811,2.32,.674,Graphite,.168)
			stroke(-3.58,-3.174,.82,-3.174,Sage,4.1)
			stroke(2.26,-3.143,3.291,-3.143,Back,5.)
			text("早 市",-1.03,-3.573)
			text("厨房",.0,3.558)
		"northyard","yardmeal":
			anchor=Vector2(g.eve.HERE.x,.0)
			paper(-8.801,-10.373,17.596,8.919)
			box(0.,-6.035,15.571,6.939,Wall)
			box(-4.125,-9.042,2.36,.521,Graphite,.21)
			box(2.207,-2.606,1.734,.54,Wall,.14)
			for i in 11:box(-.445+i*.032,-2.983-i*.56,.681,.516,Graphite,.126)
			for v in [[-2.178,-4.53,.538,.526],[4.391,-7.826,.473,.516],[-5.038,-6.18,.241,.267],[-6.16,-8.501,1.372,.649],[-5.221,-3.472,2.323,.9],[1.136,-5.269,1.032,1.004],[6.049,-7.601,2.743,.854]]:
				box(v[0],v[1],v[2],v[3],Sage,.237)
			text("堂 屋",2.079,-1.869)
			text("北 巷",-4.49,-9.773)
			text("积 雪",5.786,-6.439)
		"snowcut","nightline","firelight","midnight":
			anchor=Vector2(g.eve.HERE.x,.0)
			paper(-3.73,-3.047,7.46,6.094)
			box(0.,.0,6.24,4.672,Wall)
			box(-2.265,1.15,1.64,2.306,Graphite,.18)
			box(-2.358,-1.477,1.201,1.312,Graphite,.231)
			box(.137,2.035,1.984,.683,Wall,.117)
			box(2.529,.217,.883,1.342,Graphite,.113)
			if g.phase=="midnight":
				for j in 34:
					var p=Vector2(-.504,.049)+Vector2.from_angle(j*TAU/34.)*.782
					var q=Vector2(-.504,.049)+Vector2.from_angle((j+1)*TAU/34.)*.782
					stroke(p.x,p.y,q.x,q.y,Wall,2.)
				box(1.527,1.64,.58,.4,Wall,.23)
			else:box(-.506,.047,1.593,1.025,Wall,.224)
			box(.742,-1.926,.686,.56,Graphite,.091)
			for j in 2:stroke(-1.34,-2.27-j*.13,.971,-2.27-j*.13,Sage,1.54)
			for j in 5:stroke(-1.34+j*.5775,-2.307,-1.34+j*.5775,-2.4,Sage)
			stroke(1.61,-2.327,2.841,-2.327,Back,4.67)
			stroke(1.61,-2.327,2.041,-1.864,Wall)
			text("炕",-2.39,1.784)
			text("院 里",2.132,-2.724)
			text("窗 台",-.62,-2.763)
		"oldfair":
			anchor=Vector2(g.fair.P.x,g.fair.P.z)
			paper(-11.,-24.,22.,37.)
			for i in range(4):
				stroke(-7.77-i*.732,-4.,-7.389-i*.766,11.4,Sage,1.57)
			for i in range(15):
				stroke(-1.47,-2.-.67*i,1.77,-2.05-.67*i,Graphite,1.34)
			for s in [-1,1]:
				stroke(s*6.53,-21.6,s*6.53,-12.62,Wall,3.85)
				stroke(s*6.53,-12.62,s*1.823,-12.62,Wall,3.68)
				stroke(s*2.33,-2.,s*2.42,-12.,Graphite,1.82)
				stroke(-10.4,4.76+s*1.62,9.833,4.76+s*1.62,Wall,2.46)
			box(.0,-21.9,11.95,.975,Wall,.372)
			box(-2.159,-17.85,1.29,1.18,Graphite,.257)
			box(3.87,-17.087,3.812,3.526,Sage,.278)
			for bounds in g.fair.land.boulders:
				var mid=bounds.get_center()
				box(mid.x,mid.z,bounds.size.x*.817,bounds.size.z*.824,Wall,.266)
			text("供  桌",.016,-22.55)
			text("大 树",6.329,-18.985)
			text("山 门",-4.81,-11.346)
			text("河 滩",-8.783,1.571)
			text("旧 桥",6.69,5.063)
		"backhill":
			anchor=Vector2(g.field.P.x,g.field.P.z)
			base_hill(g)
			for i in 9:stroke(-9.756,4.648+.486*i,-.228,4.655+.497*i,Sage,1.35)
			for j in 6:stroke(3.636+j*.586,4.563,3.732+j*.581,9.435,Graphite)
			for j in 20:
				stroke(9.469+sin(.87*j)*.278,j-10.,9.469+sin(.87*j+.87)*.278,j-9.,Wall,2.)
				stroke(11.91+sin(.87*j)*.31,j-10.,11.91+sin(.87*j+.87)*.31,j-9.,Sage,2.)
			for j in 4:box(9.512+.652*j,1.741,.45,.34,Wall,.274)
			for j in 6:box(4.445+.314*j,-3.112-.686*j,.829,.569,Sage,.197)
			for item in [[-7.51,-4.634,1.576,1.342],[-7.158,-6.61,1.914,.618],[1.31,-8.379,2.43,1.44],[-3.61,1.641,1.246,.943],[-7.04,.734,1.66,1.156]]:
				box(item[0],item[1],item[2],item[3],Wall,.217)
			text("烤 火",-7.672,-8.243)
			text("土 豆 地",-5.067,3.616)
			text("玉 米",4.873,3.628)
			text("溪 水",10.727,-4.275)
			text("回 家",1.248,-9.941)
		"beanmorning":
			anchor=Vector2(g.beans.P.x,.0)
			early_shop(g)
		"waterlane":
			anchor=Vector2(g.creek.P.x,.0)
			stream_lane(g)
		"longstreet":
			anchor=Vector2(g.town.P.x,g.town.P.z)
			longstreet()
		"village","hill","apricot","homebus":
			anchor=Vector2(g.north.P.x,g.north.P.z)
			if g.late_summer.land.active:day="小满讲的那一夜"
			if g.north.land.Blue.inside(g.player.position):indoors(g)
			elif g.late_summer.land.active:evening(g)
			elif g.mill.Yard.inside(g.player.position):red_gate()
			elif g.orchard.uphill(g):bank_path(g)
			else:village(g)
		"gatehouse":
			anchor=Vector2(g.porter.P.x,.0)
			paper(-4.89,-3.48,9.78,6.94)
			box(.0,.0,8.29,5.871,Wall)
			stroke(-3.37,-2.966,1.71,-2.966,Sage,4.1)
			stroke(-4.102,-2.137,-4.123,1.376,Sage,4.)
			stroke(.84,2.934,2.098,2.934,Back,4.47)
			stroke(.84,2.934,1.474,2.136)
			text("门",1.225,1.518)
			box(-1.681,-2.647,2.546,.47,Wall,.328)
			for k in 13:stroke(-2.831+k*.188,-2.892,-2.85+k*.188,-2.422,Fog,1.)
			for x in [-2.801,-1.732]:box(x,.422,.44,.426,Wall,.341)
			for z in [.242,.556]:stroke(-2.612,z,-1.959,z,Sage,1.84)
			box(-1.953,2.616,2.68,.463,Wall,.316)
			box(3.68,.23,.938,2.372,Wall,.39)
			box(2.957,-1.932,.717,.742,Wall,.254)
			text("暖 气",-1.624,-1.383)
			text("登 记",2.527,.027)
		"roll","receipt","rewind":
			anchor=Vector2(60,0)
			paper(-10.5,-12.,21.,20.)
			for i in 7:
				for j in 7:box((i-3)*2.,2.-j*1.33,1.08,.68,Graphite)
		"four","five","home","window":
			paper(.0,-5.,9.,27.,PI*.5)
			for i in 3:
				box(1.846,8.*i,4.3,7.834,Graphite,.086)
				stroke(3.93,-1.4+8*i,3.93,1.38+8*i,Wall,3.73)
			stroke(6.,-5.,6.,21.)
			text("一 楼",5.1,-3.51)
		_:
			if phase in ["lastdesk","lastglass"]:anchor=Vector2(150,0)
			if phase in ["blackrag","raincheck"]:anchor=Vector2(g.june.Here.x,0)
			draw_room(g,phase in ["lastdesk","lastglass"])
func base_hill(g):
	paper(-42.51,-11.18,55.772,22.41)
	var points=g.field.land.up.NODES
	for i in range(1,points.size()):
		var a=points[i-1]
		var b=points[i]
		for sign_ in [-1,1]:
			stroke(a.x,a.z+sign_*1.51,b.x,b.z+sign_*1.51,Wall,1.84)
		for k in 4:
			var m=a.lerp(b,k*.25)
			var n=a.lerp(b,k*.25+.114)
			stroke(m.x,m.z,n.x,n.z,Sage,1.47)
	var poly=[[-32.,1.31],[-32.,-4.],[-41.,-4.],[-41.,7.824],[-32.,7.824],[-32.,4.331]]
	for i in range(1,poly.size()):stroke(poly[i-1][0],poly[i-1][1],poly[i][0],poly[i][1],Wall,1.926)
	for q in [[-10.828,-9.989,-10.828,1.362],[-10.828,4.381,-10.828,9.847],[-10.851,9.847,8.722,9.847],[-10.828,-9.989,8.722,-9.989]]:
		stroke(q[0],q[1],q[2],q[3],Wall,1.78)
	for j in 3:
		for k in 33:
			var x=-31.846+.598*k
			var a=x*.578+.35*j
			stroke(x,-3.3-j*1.656+sin(a)*.883,x+.598,-3.3-j*1.656+sin(a+.346)*.883,Color(Sage,.33),1.35)
	box(-38.,.696,1.45,1.052,Wall,.28)
	stroke(-39.67,-1.54,-39.09,-3.594,Wall,3.4)
	stroke(-39.464,-2.091,-38.48,-2.584,Wall,1.88)
	text("太奶奶" if g.read.has("field_name") or g.read.has("field_glass") else "树  下",-36.073,-2.917)
	text("两道弯",-23.16,-1.631)
	text("下 山",-15.821,7.861)
	text("石头墙",-14.437,-.415)

func stream_lane(g):
	paper(-20.787,-12.72,41.426,25.771)
	for s in [-1.,1.]:
		for i in 23:
			var x=-10.57+i*.934
			var h=-4.735+s*1.681
			stroke(x,h+.133*sin(x),x+.934,h+.133*sin(x+.934),Sage,1.594)
			if i%3==0:
				stroke(x,h-.53*s,x+.472,h-.509*s,Color(Sage,.473),1.177)
		for j in 4:
			var x=3.775+1.425*j
			stroke(s*x,.89,s*(x+.412),1.529,Graphite)
			stroke(s*x,.89,s*(x-.324),1.195,Graphite)
		stroke(-9.741*s,-10.54,-9.792*s,-7.205)
	for i in 6:box(.941+.185*sin(i*1.873),-3.236-.611*i,.851,.532,Sage,.403)
	for i in 4:stroke(-.797,-10.486-.387*i,1.413,-10.548-.38*i,Wall)
	for pair in [[-8.71,-7.086],[-3.97,-9.097],[-1.424,-7.849],[2.95,-10.781],[5.292,-9.784],[8.57,-7.65],[-6.61,-1.63],[4.,-.52],[7.73,-1.92]]:
		var x=pair[0]
		var y=pair[1]
		stroke(x,y-1.34,x,y,Graphite)
		for j in 2:
			stroke(x-.34-j*.1,y-.347-j*.449,x,y-1.102-j*.459,Wall)
			stroke(x,y-1.102-j*.459,x+.31+j*.11,y-.347-j*.449,Wall)
	# The gap west of the laundry is just as walkable as the main alley.
	box(-5.626,4.015,4.918,6.939,Wall,.134)
	box(-5.307,9.6,5.733,4.257,Wall,.143)
	box(5.589,4.321,5.798,7.518,Wall,.184)
	box(5.641,9.952,6.146,3.65,Wall,.145)
	for j in 4:
		box(-1.209,2.92+j*1.021,.214,.915,Sage,.77)
		stroke(-1.37,2.67+j*1.021,-1.368,2.953+j*1.021,Sage)
	stroke(-2.354,11.746,-.375,11.746)
	stroke(1.37,11.746,2.619,11.746)
	if g.read.has("creek_way"):
		var x=-2.118 if g.read.creek_way=="cloth" else .413
		for i in 7:stroke(x,1.114+i*.91,x+.058,1.553+i*.91,Color(Gold,.64),1.807)
	for j in range(3):
		var x=5.521-1.112*j
		var d=g.read.get("creek_slats",[0,0,0])[j]*.327
		stroke(x-.336,-4.725+d,x+.336,-4.725-d,Gold,1.537)
	for spec in [["洗 衣 盆",-13.877,-8.011,-7.949,-7.317],["往 山 上",-6.587,-11.464,-1.263,-11.387],["白 白 ？",13.669,-9.297,6.387,-8.884],["放 柳 叶",14.235,-5.011,6.217,-4.098],["捞 鱼",-12.769,-4.319,-4.057,-4.161],["床单背后",-13.681,4.383,-2.158,4.204],["料 槽",12.746,4.336,2.446,4.568],["回到长凳边",13.877,11.526,1.652,11.644]]:
		var sign_x=signf(spec[1]-spec[3])
		text(spec[0],spec[1],spec[2])
		stroke(spec[1]-sign_x*3.322,spec[2],spec[3],spec[4],Fog,1.045)
	text("老 屋",5.496,2.898)
	text("过 水 石",.09,-1.286)

func early_shop(g):
	paper(-14.933,-12.798,29.876,19.635)
	for s in [-1.,1.]:
		stroke(.918*s,-6.593,4.023*s,-6.593,Wall,3.)
		stroke(4.023*s,-10.658,4.023*s,.0,Wall,3.)
		stroke(4.023*s,.0,.961*s,.0,Wall,3.)
		stroke(.961*s,.0,.961*s,-.94,Graphite)
		stroke(.93*s,-6.591,.993*s,-7.232,Graphite)
		stroke(4.039*s,.0,12.73*s,.0)
	stroke(-4.023,-10.658,4.023,-10.658,Wall,3.)
	for j in 3:box(3.34,-7.44-j*1.012,.87,.87,Wall,.39)
	for t in [[-2.949,-8.701,1.424,2.471],[-1.986,-2.677,2.669,1.1],[-2.841,-5.301,1.951,1.602],[2.38,-5.523,2.85,1.276],[2.666,-2.567,2.18,1.376],[-1.253,-9.879,1.434,.949],[1.818,-10.359,1.988,.649]]:
		box(t[0],t[1],t[2],t[3],Wall,.375)
	for j in 16:stroke(j*1.642-12.854,3.781,j*1.642-12.108,3.781,Fog,1.221)
	for j in 3:
		var y=.451+j*.248
		stroke(-2.885,y,-1.812,y-.03,Sage)
	if g.read.has("bean_song"):
		var i=0
		for pair in g.read.bean_song:
			var x=2.244+i*.806
			stroke(x,.99,x,1.14+.232*pair[0],Gold,1.8)
			i+=1
	for s in [["小    床",-9.231,-9.386,-3.278,-8.921],["后头的黑缸",9.975,-9.239,3.644,-8.624],["点 豆 腐",-9.424,-5.584,-3.193,-5.327],["小 红 钟",9.461,-5.837,1.39,-5.13],["吊 布 兜",-9.641,-2.459,-2.171,-2.538],["挑 豆 皮",9.426,-3.125,2.642,-2.433],["吹 树 叶",9.455,-.742,1.86,-.273],["推车接妈妈",-9.62,1.753,-2.423,1.073]]:
		text(s[0],s[1],s[2])
		stroke(s[1]-signf(s[1])*2.783,s[2],s[3],s[4],Fog,1.)
	text("去  桥  头",6.649,5.314)

func longstreet():
	paper(-25.2,-10.51,50.4,33.19)
	for x in [-9.38,-2.596,6.726]:
		var clinic=x>1.
		var far=8.324 if clinic else 6.598
		box(x,-far*.5,8.38 if clinic else 7.333,far,Wall)
		stroke(x-1.06,.0,x+1.06,.0,Back,5.)
		stroke(x-1.06,.0,x-1.06,-1.2,Graphite)
		stroke(x+1.06,.0,x+1.06,-1.2,Graphite)
	stroke(2.47,-4.09,5.632,-4.09)
	stroke(7.81,-4.09,10.87,-4.09)
	for i in 3:box(3.58,-1.-i,.956,.781,Sage,.34)
	for a in [[-10.37,-2.785,2.37,1.124],[-6.49,-2.73,1.075,3.487],[-10.273,-5.76,5.87,1.577],[-2.56,-2.884,3.3,1.174],[-3.58,-5.69,2.512,1.386],[.484,-3.343,1.389,4.205],[6.53,-6.451,2.51,.939],[4.121,-5.153,1.925,.39],[4.756,-8.098,3.99,.51],[8.916,-2.615,2.36,.846],[11.635,3.078,2.568,1.369]]:
		box(a[0],a[1],a[2],a[3],Graphite,.221)
	for j in 13:stroke(-14.08+j*2.25,5.37,-12.91+j*2.25,5.37,Wall,1.22)
	# The two doors into the courtyard are actual gaps in the linework.
	box(-4.886,12.969,6.866,5.809,Wall,.074)
	for j in 3:
		var x=-7.99+j*2.194
		for i in 3:stroke(x,10.26+i*.244,x+1.856,10.24+i*.244,Fog,.904)
	for x in [1.74,9.523]:stroke(x,10.,x,15.859)
	for z in [10.,15.859]:
		stroke(1.74,z,3.17,z)
		stroke(4.776,z,9.523,z)
		stroke(3.17,z,3.17,z+.92)
		stroke(4.776,z,4.776,z+.92)
	for a in [[2.37,13.,.85,4.27],[7.221,12.929,4.17,1.17],[6.69,14.801,2.532,.467],[-7.19,16.813,1.32,.92],[-3.43,20.42,1.943,.813],[5.38,20.076,.814,.728]]:
		box(a[0],a[1],a[2],a[3],Graphite,.194)
	for x in [-8.283,9.523]:stroke(x,15.864,x,21.29)
	stroke(-8.283,21.29,9.523,21.29)
	for j in 6:
		var wide=j in [2,4]
		var x=-1.537-j*.718
		box(x,18.439,.688,1.355 if wide else .708,Sage if j==5 else Wall)
		if wide:stroke(x-.344,18.439,x+.344,18.439)
	for x in [.143,4.032]:
		for j in 6:
			var z=8.322+j*1.534
			stroke(x,z,x,z+.584,Color(Gold,.495),1.323)
		stroke(x,16.769,x-.343,16.119,Sage)
		stroke(x,16.769,x+.343,16.119,Sage)
	# Captions in the margin leave space between nearby pins.
	for d in [["豆腐坊",-19.415,-6.284,-13.385,-5.449],["月饼铺",-10.419,-9.304,-3.015,-7.209],
			["凳子底下",12.89,-9.277,4.689,-5.601],["老大夫",18.754,-5.53,11.716,-5.177],["三轮在这头",21.377,3.656,13.214,3.282],
			["门洞",-14.582,8.336,-.061,8.558],["馍房",15.924,12.929,10.155,13.019],
			["跳房子",-14.892,19.451,-6.211,19.297],["送到窗口",16.372,20.823,7.455,20.307]]:
		var sign_x=signf(d[1]-d[3])
		var edge=d[1]-sign_x*(len(d[0])*.821+.756)
		text(d[0],d[1],d[2])
		stroke(edge,d[2],lerpf(edge,d[3],.381),d[2],Fog,1.032)
		stroke(lerpf(edge,d[3],.381),d[2],d[3],d[4],Fog,1.033)
	text("来 时 的 路",-19.291,2.96)

func indoors(g):
	var house=g.north.land.blue
	room_name="北巷    奶奶家"
	anchor=Vector2(house.ORIGIN.x,house.ORIGIN.z)
	paper(-5.31,-5.117,11.862,6.514)
	box(.542,-2.388,11.149,4.776,Wall,.044)
	for x in [-.637,.64]:stroke(x,.214,x,-.079,Wall,2.38)
	stroke(-.608,0.,.608,0.,Back,4.37)
	stroke(-1.079,.0,-1.079,-1.36,Wall,2.6)
	stroke(-1.079,-4.78,-1.079,-2.86,Wall,2.6)
	text("西 间",-3.208,-3.366)
	text("炕",5.049,-3.473)
	text("北 屋",1.192,-1.242)
	text("掀 帘 回 院 里",.0,.875)
	box(4.626,-3.522,2.314,2.418,Graphite,.121)
	for j in 13:stroke(3.681+.146*j,-4.615,3.681+.146*j,-2.481,Graphite,.72)
	for item in [[2.613,-2.461,1.647,.982],[4.492,-1.018,1.357,1.226],[-2.986,-4.287,3.524,.973],[-2.56,-.608,1.984,.779],[-.356,-4.315,.736,.554],[1.962,-4.371,2.012,.692]]:
		box(item[0],item[1],item[2],item[3],Wall,.112)
	for v in [Vector3(-4.228,.493,-1.711),Vector3(-4.336,.361,-2.876),Vector3(4.492,.466,-1.018),Vector3(4.492,.357,-1.018)]:
		for j in 18:
			var p=Vector2.from_angle(j*TAU/18.)*v.y
			var q=Vector2.from_angle((j+1)*TAU/18.)*v.y
			stroke(v.x+p.x,v.z+p.y,v.x+q.x,v.z+q.y,Wall)
	for x in [-3.162,2.401,4.775]:stroke(x-.862,-.031,x+.862,-.031,Sage,2.91)

func evening(g):
	room_name="院门里    ·    借来的夜里"
	paper(-12.46,-10.821,12.337,11.268)
	box(-6.627,-4.981,8.167,8.819,Wall,.042)
	stroke(-9.381,-9.39,-8.023,-9.39,Back,4.65)
	text("掀 帘",-8.718,-10.037)
	stroke(-2.554,-6.396,-2.554,-4.387,Gold,3.271)
	text("午 后",-1.412,-5.41)
	stroke(-2.582,-6.347,-3.541,-5.939,Wall,1.562)
	stroke(-2.582,-4.437,-3.537,-4.791,Wall,1.562)
	for pos in [[-3.13,-3.59,.629,.691],[-6.471,-4.786,1.429,1.087],[-6.458,-5.675,.627,.533],[-4.436,-7.986,.415,.42],[-7.921,-1.966,1.953,.859]]:
		box(pos[0],pos[1],pos[2],pos[3],Wall,.083)
	for j in 11:stroke(-8.807+j*.174,-2.302,-8.807+j*.174,-1.641,Sage,.831)
	for j in 6:
		var x=-10.091+.097*cos(j*3.518)
		var z=-7.191+j*.842
		stroke(x,z,x-.164,z+.28,Sage)
		for k in 5:
			var d=TAU*k/5.
			stroke(x+.09*cos(d),z+.09*sin(d),x+.178*cos(d),z+.178*sin(d),Sage)
	if not g.read.get("husk_unlit",false):
		for i in 11:
			var d=TAU*i/11.
			stroke(-6.476+.913*cos(d),-4.791+.889*sin(d),-6.476+1.22*cos(d),-4.791+1.21*sin(d),Color("ffd18b80"),1.66)
	text("凉 床",-7.936,-.991)
	text("苇 席",-5.784,-.037)
	text("花",-10.015,-7.941)

func red_gate():
	room_name="隔壁    压面的小院"
	paper(1.173,-13.417,11.683,10.866)
	box(6.933,-8.117,8.786,9.246,Wall,.055)
	stroke(2.548,-8.288,2.548,-6.374,Back,4.52)
	for z in [-8.342,-6.337]:stroke(2.554,z,3.592,z,Gold,2.42)
	for j in 6:
		stroke(2.643+.151*j,-8.388,2.649+.151*j,-8.317,Fog,.736)
		stroke(2.643+.151*j,-6.379,2.649+.151*j,-6.279,Fog,.736)
	stroke(2.52,-7.34,1.453,-7.34,Fog)
	stroke(1.453,-7.34,1.786,-7.083,Fog)
	stroke(1.453,-7.34,1.777,-7.653,Fog)
	text("回 巷 里",1.66,-6.476)
	box(9.643,-7.47,1.133,2.926,Wall,.083)
	box(9.432,-4.242,2.621,.361,Wall,.073)
	box(5.012,-4.354,3.717,1.457,Wall,.122)
	for j in 12:stroke(3.221+.284*j,-4.852,3.489+.284*j,-3.814,Graphite,.891)
	text("马 圈",4.836,-3.074)
	text("面 案",10.196,-9.819)
	stroke(7.214,-11.762,11.029,-11.762,Wall,3.134)
	for x in [7.401,10.842]:
		stroke(x,-12.156,x,-11.185,Wall,2.276)
	for j in 3:
		for k in 6:stroke(7.877+j*.898+.104*k,-11.799,7.862+j*.898+.104*k,-11.135-.112*sin(k*4.32),Fog,1.022)
	box(3.419,-11.195,1.341,2.487,Wall,.18)
	for i in 6:
		stroke(2.953,-10.29-i*.362,3.813,-10.346-i*.362,Fog)
	for where in [Vector3(5.657,.674,-11.838),Vector3(5.657,.499,-11.838),Vector3(5.717,.321,-10.486),Vector3(5.717,.263,-10.486)]:
		for j in 22:
			var p=Vector2.from_angle(j*TAU/22.)*where.y
			var q=Vector2.from_angle((j+1)*TAU/22.)*where.y
			stroke(where.x+p.x,where.z+p.y,where.x+q.x,where.z+q.y,Wall,1.663)
	stroke(4.523,-11.836,6.681,-11.836,Fog,2.327)
	text("井 边",5.117,-9.46)

func bank_path(g):
	room_name="杏树背后    山那头"
	paper(-44.1,-16.186,35.227,17.224)
	var rail=g.orchard.Bank.BANK
	for i in range(1,rail.size()):
		var a=rail[i-1]
		var b=rail[i]
		stroke(a.x,a.y,b.x,b.y,Wall,1.491)
	for z in [-4.292,-6.231]:stroke(-14.,z,-10.27,z)
	stroke(-14.,-6.205,-15.837 if g.read.has("grove_latch") else -14.,-6.175 if g.read.has("grove_latch") else -4.304,Gold,2.93)
	text("院 子",-11.972,-7.854)
	text("上 坡",-26.711,-9.89)
	text("蓝 棚",-35.6,-14.543)
	text("两 棵 杏 树",-18.854,-10.803)
	for i in range(12):
		var t=i/11.
		var x=-29.861+7.855*t
		stroke(x,-7.546+1.364*t,x+.427,-6.141+1.34*t,Graphite,1.537)
	box(-35.16,-10.77,7.51,4.28,Fog,.182)
	for e in [-31.399,-38.943]:stroke(e,-11.545,e,-9.973,Back,3.638)
	for j in 7:stroke(-38.+.939*j,-12.764,-38.+.939*j,-8.668,Graphite)
	box(-19.45,-5.357,1.1,.69,Sage,.481)
	for tree in [Vector2(-19.487,-7.839),Vector2(-16.541,-3.144),Vector2(-40.469,-9.13)]:
		var a=tree.x
		var b=tree.y
		stroke(a,b+.77,a-.039,b-.584,Wall)
		stroke(a,b+.137,a+.512,b-.467,Wall)
		stroke(a-.035,b-.072,a-.534,b-.48,Wall)
		for i in (2 if tree.x< -40. else 12):
			stroke(a+.763*cos(i*.524),b+.643*sin(i*.524)-.492,a+.743*cos((i+1)*.524),b+.711*sin((i+1)*.524)-.492,Sage)
	for i in 32:
		var x=-41.536+i*.951
		stroke(x,-1.526+.543*cos(i*.38),x+.95,-1.526+.543*cos((i+1)*.38),Fog)

func village(g):
	paper(-14.,-49.1 if g.phase in ["hill","homebus"] else -17.74,27.,66.5 if g.phase in ["hill","homebus"] else 35.2,PI*.5)
	box(-7.296,-5.32,10.01,9.58,Wall,.065)
	if g.north.land.unlocked:
		stroke(-12.298,-6.248,-12.298,-4.275,Back,4.177)
		for z in [-6.238,-4.237]:stroke(-12.298,z,-14.122,z,Gold,2.239)
		text("杏 坡",-13.813,-5.241)
	stroke(-7.037,-.535,-5.529,-.535,Back,4.172)
	stroke(-11.866,-.427,-11.866,1.429,Wall)
	stroke(-11.866,1.429,-3.647,1.429,Wall)
	stroke(-3.647,1.429,-3.647,-.53,Wall)
	for k in 3:
		var bed=-10.953+2.677*k
		for idx in 5:stroke(bed+idx*.381,1.31,bed+.319+idx*.381,.891,Sage)
	text("小 菜 园",-8.49,2.644)
	box(-8.179,-12.221,11.059,4.771,Wall,.092)
	stroke(-9.399,-9.835,-8.122,-9.835,Back,4.37)
	stroke(-9.831,-9.921,-9.831,-14.518,Graphite)
	text("北 屋",-8.584,-12.584)
	stroke(-2.29,-6.43,-2.29,-4.231,Back,4.9)
	for side in [-1.,1.]:
		for j in 12:
			var a=j*2.-12.
			stroke(a,5.779+side*1.61+cos(j*.74)*.416,a+2.,5.779+side*1.61+cos((j+1)*.74)*.416,Fog,1.36)
		stroke(-1.+side*1.12,8.875,-1.+side*1.12,2.652,Wall,2.18)
		stroke(.27+side*1.214,2.652,.27+side*1.214,-15.78)
	for j in 9:stroke(-1.99,3.39+j*.548,.041,3.39+j*.548,Graphite)
	box(8.61,12.501,3.138,7.17,Wall,.08)
	box(4.41,-1.941,3.768,2.167,Wall,.048)
	box(6.967,-8.161,8.832,9.218,Wall,.061)
	stroke(2.527,-8.341,2.527,-6.322,Gold if not g.read.has("wrong_address") else Back,3.49)
	box(10.137,-7.736,1.022,3.863,Graphite,.133)
	stroke(7.148,-11.543,10.874,-11.543,Fog,2.424)
	text("隔 壁",6.781,-7.733)
	text("北 巷",.19,-11.72)
	for x in [-1,1]:
		for j in [1.19,4.59,7.41]:
			stroke(j,5.34+.641*x,j+1.089,5.271+.641*x,Fog)
	for pos in [Vector2(-4.41,-8.714),Vector2(-7.23,-2.906),Vector2(-12.,-3.682),Vector2(3.676,-11.934),Vector2(3.258,14.21)]:
		var x=pos.x
		var z=pos.y
		stroke(x-.58,z+.873,x+.04,z+.567)
		stroke(x+1.156,z+.58,x+.02,z+.061)
		stroke(x-.039,z-.416,x+1.156,z+.58)
		stroke(x-.039,z-.416,x+.166,z+.524)
	text("河",8.152,5.27)
	text("小 卖 部",9.04,13.017)
	if g.phase=="homebus":
		box(-3.244,-7.889,1.032,2.601,Wall,.123)
		box(-5.779,14.573,5.991,2.388,Wall,.158)
		box(-2.31,10.714,.526,1.844,Wall,.188)
		stroke(-2.58,10.728,-6.381,9.858,Fog)
		text("长 凳",-8.59,9.213)
		for j in 4:box(-4.339-j*1.065,15.283,.75,.5,Graphite,.251)
		text("班 车",-5.767,14.45)
	if g.phase not in ["hill","homebus"]:return
	for side in [-1.,1.]:
		stroke(.27+side*1.214,-15.78,-.531+side*1.844,-29.693)
		stroke(-.531+side*1.844,-29.693,.061+side*1.142,-38.74)
	for i in 14:stroke(-1.451,-17.991-i*1.346,.777,-17.991-i*1.346,Graphite)
	box(.13,-44.,7.12,4.19,Wall,.1)
	text("坡 上",7.21,-28.)

func add_mark(id,title,p,use_id="",item="",info=""):
	var pos=flat(p)
	if not bound.grow(2.).has_point(pos):return
	var entry={"id":id,"title":title,"at":p,"point":pos,"use":use_id,"item":item,"note":info}
	slots.append(entry)

func enter(g):
	active=true
	first=0
	selected=0
	lines.clear()
	shapes.clear()
	small.clear()
	slots.clear()
	tail.clear()
	day=""
	room_name=""
	quiet=false
	last_mouse=g.ui.get_local_mouse_position()
	room_plan(g)
	var pocket=g.ui.pocket
	pocket.ensure(g)
	pocket.watch(g)
	fixed=flat(g.player.position,true)
	bound=bound.expand(fixed)
	direction=Vector2.UP.rotated(-g.player.rotation.y+angle)
	var grove=g.north.running and not g.west.active and g.orchard.uphill(g)
	if not quiet:
		for id in pocket.actions.values():
			if grove:continue
			if not g.west.active and (g.late_summer.land.active or (g.north.running and g.mill.Yard.inside(g.player.position))):continue
			var act=Things.USES[id]
			add_mark(act[2],act[3],pocket.at(g,act[2]),id,act[1],act[4])
		if g.west.active:
			for id in g.west.OBJECTS:
				var obj=g.west.OBJECTS[id]
				var name=obj[1]
				if id=="exit":name="从雨棚回去"
				if id=="umbrella" and g.west.held_umbrella:name="还伞"
				add_mark(id,name,pocket.at(g,id))
		else:
			for id in g.offered():
				if grove and id not in g.orchard.TARGETS:continue
				if id=="walkform" or not g.spots.has(id):continue
				if g.north.running and g.mill.Yard.inside(g.player.position) and id not in g.mill.TARGETS:continue
				if g.north.running and not g.west.active and g.north.land.Blue.inside(g.player.position) and not id.begins_with("tile_") and id not in ["screen_door","shade_tile","shade_grain"]:continue
				var obj=g.spots[id]
				if obj[1]=="":continue
				var note=g.parcels.ACTION[id] if id==g.read.get("husk_again","") else obj[1]
				var name=TITLES.get(id,obj[1])
				if id=="peach_bowls" and g.read.has("peach_mug"):name="两碗桃和一只缸子"
				if id=="photo_wall":name="蓝底样片" if g.read.has("photo_given") and (g.read.get("photo_for")!="glass" or g.read.has("photo_pasted")) else "翻过来的旧样片"
				if id=="photo_tray" and not g.read.has("photo_roll"):note="蓝布前先试光，再回来洗相片"
				add_mark(id,name,obj[0],"","",note)
	if grove:slots.sort_custom(func(a,b):return a.point.distance_squared_to(fixed)<b.point.distance_squared_to(fixed))
	if g.phase=="longstreet" and not g.west.active and fixed.y>6.219:
		var back=[]
		var front=[]
		for it in slots:
			if it.id.begins_with("south_"):back.append(it)
			else:front.append(it)
		slots=back+front
	for j in slots.size():
		var it=slots[j]
		bound=bound.expand(it.point)
		if pocket.pin.is_empty():
			if it.use==pocket.hot and it.use!="":selected=j
			elif it.id==(g.west.station if g.west.active else g.active) and pocket.hot=="" and it.use=="":selected=j
		elif is_pinned(pocket,j):selected=j
	choose(selected)
	var envelope=bound.size.rotated(angle).abs()
	ink_scale=minf(LEFT.size.x/envelope.x,LEFT.size.y/envelope.y)
	origin=LEFT.get_center()-bound.get_center().rotated(angle)*ink_scale
	# Give two gestures on the same desk two distinct marks, preserving
	# the exact position with a short stem back to the furniture.
	var pins=[world(fixed)]
	for it in slots:
		var p=world(it.point)
		var pos=p
		var radius=32. if it.item!="" else 25.
		for attempt in 55:
			var fine=true
			for pin in pins:
				if pos.distance_to(pin)<radius:
					fine=false
					break
			if fine:break
			var r=ceilf((attempt+.1)/11.)*(radius+2.)
			pos=p+Vector2.UP.rotated(.317+.5712*attempt)*r
			pos=pos.clamp(LEFT.position-Vector2(7,7),LEFT.end+Vector2(12,21))
		pins.append(pos)
		it.pin=pos
	for point in pocket.crumbs:
		var p=flat(point,true)
		if bound.grow(.52).has_point(p):tail.append(world(p))

func choose(index):
	if slots.is_empty():return
	selected=posmod(index,slots.size())
	first=selected/LIMIT*LIMIT

func is_pinned(pocket,j):
	if pocket.pin.is_empty() or j>=slots.size():return false
	return pocket.pin.tag==slots[j].id and pocket.pin.use==slots[j].use

func list_hit(j):
	return Rect2(898.,188.+(j-first)*43.,523.,42.)

func pick(g,a):
	var p=g.ui.pocket
	if not slots.is_empty():
		var pin=slots[selected]
		if is_pinned(p,selected):p.pin.clear()
		else:p.flag(g,pin.at,pin.title,pin.id,pin.use)
		g.idle=.0
	a.close(g)

func inspect(g,a):
	var name="" if slots.is_empty() else slots[selected].item
	a.close(g)
	g.ui.pocket.open(g,name)

func input(g,a,e,k,click,p):
	if k in [KEY_ENTER,KEY_SPACE,KEY_E]:pick(g,a);return
	if k in [KEY_HOME,KEY_END]:choose(0 if k==KEY_HOME else -1)
	if k in [KEY_W,KEY_UP]:choose(selected-1)
	if k in [KEY_S,KEY_DOWN]:choose(selected+1)
	if k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		var by=1 if k in [KEY_D,KEY_RIGHT] else -1
		if slots.size()>LIMIT:
			choose(posmod(first/LIMIT+by,ceili(float(slots.size())/LIMIT))*LIMIT)
		else:choose(selected+by)
	if not e is InputEventMouse:return
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP:choose(selected-1);return
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN:choose(selected+1);return
	if not click and e.position.distance_to(last_mouse)<1.:return
	last_mouse=e.position
	if click:
		if BIND.has_point(p):pick(g,a);return
		if ITEM.has_point(p) and not slots.is_empty() and slots[selected].item!="":inspect(g,a);return
		if slots.size()>LIMIT and Rect2(1233,104,172,70).has_point(p):
			input(g,a,null,KEY_RIGHT if p.x>1319. else KEY_LEFT,false,p)
			return
	var best=21.
	var next=-1
	for j in slots.size():
		var dist=slots[j].pin.distance_to(p)
		if j>=first and j<first+LIMIT and list_hit(j).has_point(p):dist=0.
		if dist<best:
			best=dist
			next=j
	if next>=0:
		choose(next)
		if click:pick(g,a)

func plan(u,a):
	for shape in shapes:
		var rect=shape[0]
		var r=Rect2(world(rect.position),Vector2.ZERO).expand(world(rect.end)).abs()
		if shape[2]:u.draw_rect(r,Color(shape[1],shape[2]))
		for start in [r.position,r.end]:
			u.reply.pencil(u,start,Vector2(r.get_center().x*2.-start.x,start.y),shape[1],1.24)
			u.reply.pencil(u,start,Vector2(start.x,r.get_center().y*2.-start.y),shape[1],1.04)
	for s in lines:u.reply.pencil(u,world(s[0]),world(s[1]),s[2],s[3])
	for entry in small:
		var at=world(entry[1])
		var can_write=at.x>52 and at.x<813 and (not stairwell or at.distance_to(world(fixed))>32.)
		for slot in slots:
			if at.distance_to(slot.pin)<(21. if stairwell and entry[0] in ["一楼","二楼","三楼"] else 38.):can_write=false
		if can_write:a.mark(u,entry[0],at+Vector2(0,8),20,Color(Sage,.73),1)
	for j in range(1,tail.size()):
		var pos=tail[j]
		var delta=pos-tail[j-1]
		if delta.length()<.99 or stairwell and delta.length()>3.*ink_scale:continue
		var tint=Color(Sage,.16+.563*float(j)/tail.size())
		var step=delta.normalized()
		u.draw_line(pos-step*2.,pos+step*2.,tint,1.61,true)
	var here=world(fixed)
	if not quiet:
		for i in slots.size():
			var slot=slots[i]
			var point=world(slot.point)
			var hot=selected==i
			var warm=is_pinned(u.pocket,i)
			var c=Gold if hot else (Color("d4b189") if warm else Chalk)
			if point.distance_to(slot.pin)>2.:
				u.reply.pencil(u,point,slot.pin,Color(c,.619),1.18)
				u.draw_circle(point,2.,Color(c,.67),true,-1,true)
			var p=slot.pin
			if hot:
				var tip=here-p
				if tip.length()>75.:
					var rc=Color(Gold,.378)
					# A faint bearing, not a path through walls.
					var n=tip.normalized()
					for h in range(3):u.draw_line(p+n*(25.+8.*h),p+n*(29.+8.*h),rc,1.78,true)
			if slot.item!="":
				u.draw_circle(p,17.,Color(Back,.844),true,-1,true)
				Hatch.mark(u,slot.item,p,c,.696 if hot else .605,-.169)
			else:
				u.draw_circle(p,6.5,Back,true,-1,true)
				u.draw_circle(p,5.2,c,hot or warm,-1. if hot or warm else 1.7,true)
			if hot or warm:
				var size=(20. if slot.item!="" else 12.)+.745*sin(a.time*3.)
				u.draw_arc(p,size,-1.4,4.34,41,c,1.67,true)
				u.draw_arc(p+Vector2(1,2),size+.643,-1.9,1.37,19,Color(c,.62),1.06,true)
	# Point of the chalk arrow follows the actual camera, even on the
	# sideways pages used for long halls and the river.
	var path=PackedVector2Array()
	for q in [Vector2(0,-14),Vector2(8,9),Vector2(0,5),Vector2(-8,9),Vector2(0,-14)]:
		path.append(here+q.rotated(direction.angle()+PI*.5))
	u.draw_polyline(path,Back,4.,true)
	u.draw_colored_polygon(path.slice(0,4),Gold)
	u.draw_polyline(path,White,1.1,true)

func draw(u,a,cursor):
	plan(u,a)
	a.mark(u,room_name,Vector2(56,146),35,White,0,489)
	a.mark(u,day,Vector2(803,143),22,Sage,2,268,u.press.narrow)
	if quiet:
		a.mark(u,"这张图，画过了。",Vector2(916,203),35,Gold)
		a.mark(u,"走到拐角的时候，",Vector2(919,287),26)
		a.mark(u,"墙上又贴了一张。",Vector2(919,334),26)
		a.mark(u,"H    想想下一步",Vector2(1393,555),23,Sage,2)
	elif slots.is_empty():
		a.mark(u,"再走两步，看看。",Vector2(918,278),32,Gold)
	else:
		var pocket=u.pocket
		var entry=slots[selected]
		var carried=entry.item!=""
		var pointed=is_pinned(pocket,selected)
		a.mark(u,"这附近",Vector2(916,148),32,Chalk)
		if slots.size()>LIMIT:
			var label="‹    "+str(1+first/LIMIT)+" / "+str(ceili(float(slots.size())/LIMIT))+"    ›"
			a.mark(u,label,Vector2(1318,143),22,Sage,1,167,u.press.narrow)
		for i in range(first,mini(first+LIMIT,slots.size())):
			var pos=list_hit(i).position+Vector2(58,29)
			var slot=slots[i]
			var on=i==selected
			var ink=Gold if on else (Color("d4b189") if is_pinned(pocket,i) else Chalk)
			if on:u.press.corner(u,pos-Vector2(51,9),ink)
			if slot.item!="":Hatch.mark(u,slot.item,pos-Vector2(18,8),ink,.638,-.147)
			else:
				var xy=pos-Vector2(18,8)
				u.draw_circle(xy,3.883,ink,on,-1. if on else 1.27,true)
			a.mark(u,slot.title,pos+Vector2(17,0),28 if on else 24,ink,0,398)
			if is_pinned(pocket,i):a.mark(u,"记",Vector2(1393,pos.y),21,Sage,2)
		var delta=flat(entry.at)-fixed
		var steps=roundi(delta.length()/.644)
		var dest="就在跟前" if steps<=2 else "隔着大约 "+str(steps)+" 步"
		if stairwell:dest=["三楼和二楼半","二楼","一楼半和院里"][floor_no(entry.at,false)]
		a.mark(u,dest,Vector2(803,674),20,Sage,2)
		var help=entry.note
		if carried:
			Hatch.mark(u,entry.item,Vector2(951,527),Gold,1.091,-.16)
			a.mark(u,Things.OBJECT[entry.item][0],Vector2(996,531),24,Gold,0,255)
			a.mark(u,"I   翻看",Vector2(1393,527),21,Gold if ITEM.has_point(cursor) else Sage,2)
			a.mark(u,help,Vector2(996,568),23,Chalk,0,404)
		elif help!="" and entry.title!=help:
			a.mark(u,help,Vector2(1393,548),24,Sage,2,464)
		else:a.mark(u,"走近了，再看一眼。",Vector2(1393,548),23,Sage,2)
	var legend="箭头是我，虚线是来路。" if tail.size()>2 else "箭头是我，圆圈是可以停下的地方。"
	a.mark(u,"从左往右下楼。金色小箭头朝下。" if stairwell else legend,Vector2(58,674),22,Sage)
	var word="收起" if slots.is_empty() else ("擦掉标记" if is_pinned(u.pocket,selected) else "记住方向")
	a.mark(u,"E    "+word,Vector2(1393,632),29,Gold if BIND.has_point(cursor) else Chalk,2)
