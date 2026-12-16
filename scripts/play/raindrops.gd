extends RefCounted
# Exposed shoulders at fixed posts along the path. Standing still, opening
# the menu and different frame rates never count as extra rain.
const GATE=26.05
const DRY_FROM=8.
const DRY_TO=14.9
const SHELTER=11.564
const POSTS=[.5,1.5,2.5,3.5,4.5,5.5,6.5,7.5,15.5,16.5,17.5,18.5,19.5,20.5,21.5,22.5,23.5,24.5,25.5]
const CALL=[0,1,2,1]
const GAP=[.42,.25,.47,.56]
const MINE=1
const HERS=2
const LABELS=["两双球鞋","我的袖口","她的袖口","两边袖口"]
const LINE=[
	["陈小满|你看，咱俩肩膀都没湿。","远然|鞋算不算？","陈小满|你先把脚从水坑里拿出来再说。"],
	["陈小满|喂，你换到我这边来。","远然|这时候换，正好两边都湿。","陈小满|把你左手给我。我给你拧拧。"],
	["远然|你肩膀怎么湿了一大片。","陈小满|风一吹，你就在那儿往回拽。我还当你不让我进来。","远然|我把伞柄塞到她手里，往里站了站。"],
	["远然|我拧了拧左边袖子。小满拧了拧右边。","陈小满|这要是拼一件，正好一件干的，一件湿的。"]]

static func cover(distance):
	return distance>=DRY_FROM and distance<DRY_TO

static func breeze(d):
	return .212*sin(.667*d-.24)+.104*sin(.941*d-.61)

static func beside(d):
	return .682+.071*sin(d*.894+.65)

static func sign_of_rain(d,center):
	var middle=center+breeze(d)
	var wet=0
	if middle>.521:wet|=MINE
	if middle<beside(d)-.517:wet|=HERS
	return wet

static func pass_posts(route,d0,d1,c0,c1):
	while route.size()<POSTS.size() and POSTS[route.size()]<=d1:
		var point=POSTS[route.size()]
		var lean=lerpf(c0,c1,clampf((point-d0)/maxf(.0001,d1-d0),0.,1.))
		route.append(sign_of_rain(point,lean))

static func sleeves(route):
	var left=route.count(MINE)
	var right=route.count(HERS)
	return (MINE if left>=6 else 0)|(HERS if right>=6 else 0)

static func valid(r):
	if not r.has("rain_reply"):return not (r.has("rain_path") or r.has("rain_beats"))
	if r.rain_reply not in ["meet","mail"]:return false
	if not r.get("rain_path") is Array or r.rain_path.size()!=POSTS.size():return false
	for n in r.rain_path:
		if not n is int or n not in [0,MINE,HERS]:return false
	if not r.get("rain_beats") is Array or r.rain_beats.size() not in [0,4]:return false
	for n in r.rain_beats:
		if not n is int or n<0 or n>2:return false
	return true
