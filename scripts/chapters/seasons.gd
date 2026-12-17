extends RefCounted
# Keep the ten save ids intact. There are five separate stretches of life
# after the desk move. Map, pause, resume and in-world captions share them.
const Calendar=preload("res://scripts/chapters/timetable.gd")
const SEVEN=[
	["monday","隔了两排","snow"],
	["exhibit","等她下班","lane"],
	["village","一起回村","village"],
	["homebus","去她家","lane"],
	["dorm","高三了","evening"]]

static func seventh(phase):
	var part=-1
	for id in Calendar.CHAPTERS[7].split(" "):
		if part+1<SEVEN.size() and id==SEVEN[part+1][0]:part+=1
		if phase==id:return part
	return -1

static func title(phase,otherwise):
	var page=seventh(phase)
	return SEVEN[page][1] if page>=0 else otherwise

# The words concern the time and the place. Never toast a completion or
# tell the player what they ought to feel about a return.
const CUTS={
	"newmate_day":["九月一日","二〇〇〇年    高二（三）班"],
	"duty_day":["轮到咱俩了","十月    放学后"],
	"exam_day":["早读","十一月十日    月考"],
	"saturday_day":["星期六","十一月    后街口"],
	"winter_day":["家长会那天","十二月十五日    高二（三）班"],
	"new_day":["隔了两排","十二月十八日    星期一"],
	"yard_day":["窗花","二〇〇一年    除夕"],
	"spring_day":["春天那张画","四月十三日    作品展"],
	"shop_day":["等她下班","五月一日    旧菜站"],
	"dorm_day":["高三了","九月    三〇六"],
	"loft_day":["二楼半","二〇〇二年    元旦"],
	"stand_day":["最后一节体育课","四月    西看台"],
	"photo_day":["毕业照","二〇〇二年    六月"],
	"adult_day":["又到六月","二〇〇六年    县中"]}
const ARRIVALS={
	"newmate":"newmate_day","duty":"duty_day","rank":"exam_day","ride":"saturday_day",
	"girl":"winter_day","camera":"photo_day","lastdesk":"adult_day"}
static func arrival(phase):
	if phase=="bus":return "末班车    ·    二〇〇六年    六月"
	return caption(ARRIVALS.get(phase,""))

static func caption(cue):
	if not CUTS.has(cue):return ""
	return CUTS[cue][0]+"    ·    "+CUTS[cue][1]
