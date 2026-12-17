extends RefCounted
# Central list of runtime resources, used by both the PCK builder and the
# reference checker. Never walk the project root, archives or incoming art.
static var VERSION:String:
	get:return str(ProjectSettings.get_setting("application/config/version"))
const Score=preload("res://scripts/audio/score.gd")
const ROOMS={
	"Tassels08":["wait_for_mum","诊所锦旗底下、雨后的院子、搪瓷桶、分开穿的胶靴","world/tassels"],
	"Tailboard08":["three_wheels","三轮车斗、两把板凳、铁丝圈、沿街门面、玉米地、河湾桥与抄近道的黄黄","world/tailboard"],
	"StoneFair08":["stone_fair","小时候过会，桥底大石、扁担和果篮、山门、树杈和供桌","world/stone_path"],
	"Hawthorn08":["hawthorn","石头墙外两道弯，坡顶的杨树、玻璃杯和能剥开的橘子","world/upland"],
	"October08":["october","小时候的十月，土豆地、沙棘、溪水、白鹅和火堆","world/terrace"],
	"FlourYard08":["flour_yard","对街卷帘门、粮站宿舍门洞、后院、馍房、吊篮与地上八间房","world/flour_yard"],
	"BeanMorning08":["bean_morning","清晨作坊，吊袋、红闹钟、晾豆皮的浅盆、纸窗和车后座","world/bean_house"],
	"WaterLane08":["water_lane","躲鹅的土巷、老床单、溪水、过水石、柳叶和白狗","world/water_lane"],
	"TownStrip08":["town_strip","河湾长街、豆腐坊、月饼铺、诊所与等在街口的三轮车","world/town_lane"],
	"TerminalRoom07":["terminal_room","微机室、十七号机、演示台、软盘和后排鞋架","world/terminal_room"],
	"BlueBowl07":["blue_bowl","小满的搪瓷碗，豁口、胶布和半截粉笔","world/borrowed_bowl"],
	"MealCat07":["meal_cat","旧木箱里的食堂猫、折纸鱼、领条和活动前爪","world/canteen_cat"],
	"DeskPens07":["meal_cat","征文旁的练习夹、两支活动钢笔","world/match_paper"],
	"SlideLamp07":["slide_lamp","家长会的透射式投影仪、折叠反光盖、挂轴和银幕","world/slide_lamp"],
	"CountyCoach07":["coach_station","县汽车站、早班客车、茶叶蛋摊与邮政代办所","world/coach_yard"],
	"CanvasCase07":["canvas_case","行李台帆布箱、活动箱盖、画夹与随身六件","play/case_game"],
	"TicketBook07":["thumbbook","尾声车票翻页册、旧钉、铅笔、橡皮与木屑","world/ticket_book"],
	"LetterScale07":["letter_scale","邮政机械秤、四种邮票、信封、纪念戳与夹寄物","play/post_game"],
	"RainPath07":["rain_path","县中东门雨廊、搪瓷盆、第四把伞和收发室","world/rain_path"],
	"Watchmaker07":["watchmaker","修表铺，双摆校时架、十九只旧钟、修理单和报饭针","world/watch_shop"],
	"NorthWindow07":["north_window","旧菜站，北窗小饭桌、四把凳子、示教算盘和脚踏缝纫机","world/market"],
	"Line7":["lastbus","七路车厢、车内扶手和后门","chapters/line_7"],
	"Bleachers06":["sports","西看台、跑道、铁路线和两架纸飞机","world/sports_day"],
	"CoolNight08":["cool_night","夏夜小桌、竹凉床、灯绳、扑克牌与收音机","world/july_lamp"],
	"Porter08":["gatehouse","县中传达室、木椅、失物格、七只翻面针织手套与毛线绞","world/porter_room"],
	"Midnight08":["last_bowl","守岁圆桌、八格糖盘、第三锅饺子与铝饭盒","world/new_year_table"],
	"MillYard08":["kneading","巷口红铁门、压面机、竹竿、井盆小虾与马圈里的母鸡","world/mill_yard"],
	"ParcelSeat08":["waiting_stool","桥头长凳、红提篮、油纸包、父亲的外套与袖扣","play/pick_luggage"],
	"Husk08":["sunflower_supper","赶车前的院子、葵花盘、黑炉灶、搪瓷盆与一筐杏","world/after_sun"],
	"SpringPane08":["spring_pane","北屋台阶、敲响的旧炉筒、杏树纸鸢、瓦檐上的猫和那双手套","world/spring_pane"],
	"BlueRoom08":["blue_kitchen","北屋和西间、炕、蒸碗、缸底钢镚儿、门帘和风扇","world/blue_room"],
	"HighBank08":["high_bank","院后的铁门、杏树、接水的茶缸、石台和半山的蓝棚","world/high_bank"],
	"OldStable08":["horse_stall","水库后面的马圈、草笸箩、母鸡、鸡蛋、白白和那床蓝棉被","world/horse_stall"],
	"Garden08":["riverside_beds","河岸菜畦、三行蔬菜、牵牛花、果篮、黄黄的窝和旧蓝棉被","world/bean_walk"],
	"NorthLane06":["north_lane","暑假北巷、河湾、十二号院、黄黄与社庙","world/village"],
	"PenLid06":["pen_lid","从蓝钢笔上拔下的铜夹笔帽","world/pen_lid"],
	"ReturnSteps06":["photo_steps","三〇六的纸船、给小满的票根和合影台上的旧物","world/seat_ticket"],
	"InkPress06":["borrowed","一只右手和从口袋里取出的橡皮章","world/desk_print"],
	"Handset06":["county_mobile","远然的直板手机、红绳、磨花的拨号键和握手机的手","world/last_call"],
	"BusWindow06":["passing","县中站、隔离栏和修车摊","world/conductor"],
	"EastGate06":["east","铁门、站牌、毕业照、搬空的教室、后墙上的报纸、吊扇调速器","chapters/semester"],
	"Classroom06":["classroom","窗框、课桌、玻璃和粉笔槽","world/room"],
	"Seatwork06":["seatwork","课桌上的作业、英语磁带、水壶和借书证","world/room"],
	"Quarter06":["quarter","家属楼、晾衣杆、喜鹊与四季杨树","world/room"],
	"Kept06":["kept","铁盒、画本、粉笔擦和倒带铅笔","world/room"],
	"FirstDay06":["firstday","新同桌、笔袋与橘子","chapters/autumn"],
	"Sunspot06":["noon","眼操检查夹、停表、山影和操场","world/under_chalk"],
	"Bulletins06":["postings","公示栏、通知和夹子","play/backboard"],
	"Notebook06":["notebook","画本和手翻纸页","play/notebook"],
	"Pavilion06":["pavilion","长亭、汽水摊、起跑线和书包","chapters/pavilion"],
	"Practice06":["practice","早读随堂卷","chapters/morning"],
	"Breakfast06":["canteen","一食堂、窗口、餐具和回收台","chapters/refectory"],
	"Faculty06":["faculty","高二年级组和座机","chapters/report"],
	"Saturday06":["saturday","县城后街、车道、两间理发铺、画室和音像店的过门","chapters/saturday"],
	"SnowCourt08":["new_year","除夕雪院、刷糨糊、堆雪人、旺火、大烩菜和电光棒","world/snow_court"],
	"Eve06":["winter_room","北巷除夕、堂屋、红电话、炕头、灶台与窗外雪院","chapters/eve"],
	"DrySlate06":["dry_slate","六月考场、旧抹布、搪瓷桶、桌签与同学录","chapters/june"],
	"Cassette06":["cassette","后街音像门市、双卡录音机、电子琴与借碟单","chapters/booth"],
	"Evening06":["evening","四班、五班和门后亮着灯的饭桌","world/room"],
	"Landing06":["landing","四〇二门内的楼道和家里","chapters/landing"],
	"Yard06":["yard","椅阵、楼门和签字桌","world/court"],
	"Borrowed06":["attendance","临时家长座和到会翻牌器","chapters/visiting"],
	"Snowgate06":["snowgate","初雪、推车和校门","chapters/snow_walk"],
	"PeachYard08":["peach_yard","后巷六号小满家、平房、晾衣绳、葡萄架、两把勺子、七片黄桃、相册、课本和搪瓷缸","world/peach_yard"],
	"Xiangyang08":["xiangyang","向阳照相馆、样片墙、试光台、领子和花、搪瓷盆、暗房放大机、旧照背面、胶布和可动显影盘","world/xiangyang"],
	"OvenShift08":["oven_shift","八月十四的镇上，两层抽盘、铁模压花、油纸、月饼和自行车饭盒","world/oven_shift"],
	"HalfStorey08":["half_storey","元旦老厂家属院、四折楼梯、冻梨、铝勺、晾衣杆、搪瓷盆、麻雀、车票、纸飞机、车筐饭盒和朝车棚的南窗","world/half_storey"],
	"Dorm306":["dorm","三〇六床铺、挂衣、纸影戏、玻璃瓶、铁皮手电和三幅粉笔画","chapters/dormitory"],
	"LateStudy06":["night_study","楼梯、门禁和熄灯前的窗","chapters/night_study"],
	"ByWeight":["weight","散场旧书、收据与弹簧秤","world/salvage"],
	"WestWing06":["west","西楼雨廊、三间屋和球台","world/west"],
	"Homeroom06":["tape_deck","回听用的磁带机","play/deck"],
	"WalkForm06":["walk_form","讲台上的两联路线表、复写纸和钢笔","play/walk_form"],
	"Pocket06":["satchel","校服口袋与十五件旧物，另借用 Oxide06 的磁带","ui/touchable"],
	"Oxide06":["oxide","倒带用旧磁带、两盘卷芯、半支木铅笔和刻字课桌","ui/oxide"],
	"Receiver06":["receiver","晚自习试音桌、收音机、旧挎带、天线与可拨动的旋钮","ui/fm_set"],
	"ReturnDesk06":["desktop","片尾木桌、铁盒、刨花和瓶盖","ui/keepsakes"]}
const ACTORS=["Xiaoman06","Father06","Xiaoman"]
const FONTS=["LXGWWenKai-Medium.ttf","SmileySans-Oblique.ttf","LXGWWenKai-OFL.txt","SmileySans-OFL.txt"]
const CHECKS=["chapters","threads","route","apricot_route","walk","west_walk","stations","receiver","afterimage","landing","dorm","resale","window_ride","keepsakes","visiting","sunspot","pages","soundstage"]

static func scan(path,kind,items):
	for stem in DirAccess.get_files_at("res://"+path):
		if stem.get_extension()==kind:items.append(path+"/"+stem)
	for folder in DirAccess.get_directories_at("res://"+path):
		if not folder.begins_with("."):scan(path+"/"+folder,kind,items)

# Tripo handoff names are reserved for source models. A reviewed game
# copy gets its own name, rig, build recipe and ACTORS entry.
static func inbox(path):
	return path.get_base_dir()=="assets/actors" and path.get_file().begins_with("AfterClass_") and path.ends_with(".glb") and path.get_file().length()>"AfterClass_.glb".length()

static func files():
	var result=["project.godot","scenes/main.tscn","assets/props/Recorder.glb","assets/props/Fare.png"]
	for room in ROOMS:result.append("assets/scenes/"+room+".glb")
	for actor in ACTORS:result.append("assets/actors/"+actor+".glb")
	for track in Score.ALL:result.append("assets/music/"+track+".wav")
	for item in FONTS:result.append("assets/fonts/"+item)
	for test in CHECKS:result.append("tests/"+test+".gd")
	scan("scripts","gd",result)
	scan("shaders","gdshader",result)
	result.sort()
	return result
