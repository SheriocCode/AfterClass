extends RefCounted
# Saved inputs only. A chair belongs to a child, not to a score.
# Use these rules for staging, dialogue, journals and QA.
const NAMES=["小琴","牛牛","大冬","小冬"]
const PAINT=["d37961","81b9a2","f0bb6a","8faaca"]
const START=[3,1,5,0]
const LEDGER=[3,4,0,1]
const POINTS=37
const CENTER=100
const LABEL={"teach":"周日画桌","carry":"送饭的人","post":"窗边画袋","nap":"歇一晌","guest":"第五只碗"}
const NOTICE={"teach":"周 日    来 画 画","carry":"各 摊    凭 票 取 饭","post":"一 张    换 一 张","nap":"午 后    两 点 再 来","guest":"晚 班    来 人 签 到"}
const RESULT={
	"teach":"两个人各带半个上午，北窗底下给来画画的留个座。",
	"carry":"坐不下的画桌没开张。他们把饭送到摊上，路上一起画。",
	"post":"小满让每个人往宽布兜里放一张画，隔一礼拜来拿她的回画。",
	"nap":"小满把歇晌也写上了牌子。那个钟头，她跟妈妈轮着去睡。"}
const TESTS=["小琴得看见东边的门。","牛牛用左手，得挨最左边。","大冬和小冬要挨着看一本书。"]

static func valid_seats(plan):
	if not plan is Array or plan.size()!=4:return false
	var taken=[]
	for item in plan:
		if not item is int or item<0 or item>=6 or item in taken:return false
		taken.append(item)
	return true

static func seat_at(plan,slot):
	return plan.find(slot)

static func swap(plan,kid,slot):
	var layout=plan.duplicate()
	var other=plan.find(slot)
	if other>=0:layout[other]=plan[kid]
	layout[kid]=slot
	return layout

static func needs(plan):
	return [plan[0]%3==2,plan[1]%3==0,abs(plan[2]-plan[3])==1 and (plan[2]<3)==(plan[3]<3)]

static func free_window(plan):
	return not 1 in plan

static func valid_stitch(points):
	if not points is PackedByteArray or points.size()!=POINTS:return false
	for v in points:
		if v>2*CENTER:return false
	return true

static func width_at(i):
	var t=clampf((float(i)-4.)/(POINTS-9.),.0,1.)
	return 61.*sin(PI*t)*(.91+.14*cos(PI*4.*t)) + 9.

# The curve is retained, even if the player changes their mind mid-pedal.
static func pocket(r):
	if not r.has("noon_stitch"):return ""
	var bias=0
	for i in range(6,POINTS-6):bias+=int(r.noon_stitch[i])-CENTER
	if bias>468:return "page"
	if bias< -468:return "spoons"
	return "fold"

static func result(r):
	match r.get("noon_voice",""):
		"help":
			if r.has("noon_seats") and free_window(r.noon_seats):return "teach"
			return "carry"
		"chalk":
			if pocket(r)=="page":return "post"
			return "nap"
	return "guest"

static func valid(r):
	if r.has("noon_seats") and not valid_seats(r.noon_seats):return false
	if r.has("noon_stitch") and not valid_stitch(r.noon_stitch):return false
	if r.has("noon_count") and (not r.noon_count is int or r.noon_count<0 or r.noon_count>9):return false
	if r.has("noon_rank") and (not r.noon_rank is bool or not r.has("noon_seats")):return false
	if r.get("noon_voice","") not in ["","help","chalk"]:return false
	if r.get("noon_after","") not in ["","stay","pass","send"]:return false
	return true

static func marks(r):
	var v=[]
	if r.has("noon_seats"):
		var place=r.noon_seats
		if free_window(place):v.append("北窗空了一个座")
		else:v.append(NAMES[place.find(1)]+"挨着北窗")
	if r.has("noon_stitch"):
		v.append({"page":"能摊平一页画","spoons":"插得下四双筷子","fold":"一张纸对折两次"}[pocket(r)])
	if r.has("noon_count"):
		v.append("算珠上拨了个"+str(r.noon_count))
	return v
