extends RefCounted
# Entries share the paper trail's exact scene and physical target. A corner
# means the player put something down halfway, never that a room is missing.
const Trail=preload("res://scripts/chapters/paper_trail.gd")
const WORDS={
	"snowcap":"我妹捧着个帽子，在雪地里等我。",
	"coldtube":"筒子还没放稳，先搁在台阶上。",
	"couplet":"门上还有糨糊。别让风把那半张吹跑。",
	"tower":"旺火才垒了一半，最尖的那块归我。",
	"scoop":"勺子就搁锅沿上。盛到谁了？",
	"eight":"糖给姑姑留了一份没有？我打开看看。",
	"steel":"刚才那一盘，筷子还搭在碗上。",
	"warmegg":"白白还睡着，别叫醒它。你手里那个呢？",
	"handmill":"面条还搭在隔壁的竹竿上。去喊一声。",
	"shirt":"那件衣裳还得我兜着。小满一松手就掉。",
	"rollhome":"石台上那盘杏核，谁也不许动。",
	"ninety":"听，山上那只搪瓷缸又响了一声。",
	"houses":"我那块石头还压在地上。接下来该换脚了。",
	"hoist":"吊篮又放下来了。楼上还有人等馍。",
	"sill":"小满在窗台上放了一片叶子。吹到哪儿了？",
	"willow":"柳叶还卡在水里。刚才搬了哪块石头？",
	"cards":"那手牌给我扣在东墙根儿，别让人偷看。",
	"frozen":"梨搁在姥姥家窗台上。冰还没揭完。",
	"little":"小人书夹了一根毛线，翻开看看。",
	"oneinch":"领子都折好了。还没按过快门。",
	"silver":"暗房那半张相片还泡在盘里。",
	"inframe":"水快滴干了，绳上还有一张没取。",
	"ripples":"手电筒不用抠电池。把瓶子端平了，接着照。",
	"oldglue":"王杰手里还有半段胶布。凳子给他扶着点儿。",
	"yellowfruit":"葡萄架底下，那把长勺还在你碗里。",
	"hotiron":"烤盘还在架子上。要不要再烤一会儿？",
	"bowtie":"油纸上压着我的铅笔。还有半截儿红线。"}
const BACK={
	"snowcut":["nightline","firelight"],
	"yardmeal":["midnight"],
	"longstreet":["beanmorning","waterlane"]}
const NAMES={
	"snowcut":"剪窗花","nightline":"姑姑来电","firelight":"看旺火",
	"yardmeal":"旺火","midnight":"第三锅",
	"longstreet":"镇上","beanmorning":"四点半","waterlane":"过小溪"}
const CLUE={
	"nightline":"那边有人提着水桶喊我姑。她把电话往灶边挪了挪。",
	"firelight":"奶奶还等着我扶一把门。屋里人都坐齐没有？",
	"midnight":"奶奶说不等我了。锅里还烧着一锅水。",
	"beanmorning":"这会儿轮到小满八岁。她妈该骑车过桥了。",
	"waterlane":"小时候，踩着青石过这条水。树根底下趴着条白狗。"}

static func left(r,id):
	match id:
		"snowcap":return r.get("yard_roll",0)>0 and not r.has("yard_hat")
		"coldtube":return r.has("pipe_pose") or r.has("pipe_draft")
		"couplet":return r.get("yard_pastes",0)>0 and not r.has("yard_word")
		"tower":return r.get("yard_rows",0)>0 and not r.has("yard_coal") and r.yard_rows<3
		"scoop":return not r.get("yard_bowls",[]).is_empty() and not r.has("yard_stew") and r.yard_bowls.size()<3
		"eight":return not r.get("feast_tin",{}).is_empty() and r.feast_tin.size()<3
		"steel":return not r.get("feast_taps",[]).is_empty() and not r.has("feast_luck")
		"warmegg":return r.has("patch_shell")
		"handmill":return r.get("mill_sets",0)>0 and r.mill_sets<3 and not r.has("mill_share")
		"shirt":return r.has("grove_catch") and not r.has("grove_share")
		"rollhome":return r.has("grove_round") and not r.has("grove_game")
		"ninety":return r.has("grove_jug") and not r.has("grove_water")
		"houses":return r.has("town_stone")
		"hoist":return r.get("town_baskets",[]).size()==1
		"sill":return not r.get("bean_draft",[]).is_empty()
		"willow":return r.has("creek_slats") and not r.has("creek_leaf")
		"cards":return r.has("husk_hands") and not r.has("husk_guard")
		"frozen":return r.has("loft_keel") and not r.has("loft_ate")
		"oneinch":return r.has("photo_pose") and not r.has("photo_roll")
		"silver":return r.has("photo_roll") and r.photo_roll.any(func(shot):return not shot.dry)
		"ripples":return r.has("jar_mask") and not r.has("jar_seen")
		"oldglue":return r.has("photo_tabs") and not r.has("photo_pasted")
		"yellowfruit":return r.has("peach_portions") and not r.has("peach_served")
		"inframe":return r.has("photo_keep") and not r.has("photo_given")
		"hotiron":return r.has("batch_oven") and not r.has("batch_gold")
		"bowtie":return not r.get("batch_paper",[]).is_empty() and not r.has("batch_knot")
		"little":return r.has("loft_draft") and not r.has("loft_page")
	return false

static func all(r):
	var list=[]
	for id in WORDS:
		if left(r,id):list.append(Trail.find(id))
	return list

static func doors(r,main,last):
	var out=[main]
	for id in BACK.get(main,[]):
		if id==last or id in r.get("lane_visits",[]):out.append(id)
	return out
