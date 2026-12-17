extends RefCounted
# Navigate by key presses and yaw, including real collision resolution.
var g
var tree
var second
var downstairs="--porter" in OS.get_cmdline_user_args()
var choices=0
var town_waited=false
var first_marks=0

# The script desk compares actual caption history in QA, never a player's
# saves. Use history offsets as receipts, since an option can end an event.
var proof=false
var page_start=0
var previous_pages=[]
var rows=[]
var picked={}
var phase=""
var next_id=""

# Following an invitation reopens the same dialogue history in a new
# SceneTree child. Only the array of newly written bookmarks starts over.
func seal_visit():
	if not proof:return
	tree.physics_frame.disconnect(record_words)
	record_words()
	assert(g.ui.history.size()==rows.size() and picked.size()==choices)
	previous_pages+=g.saves.written
	phase=""
	next_id=""

func record_words():
	if not proof:return
	while page_start<g.ui.history.size():
		var row=g.ui.history[page_start]
		var id=g.phase if phase=="" else phase
		var record=[id,next_id,row[0],row[1]]
		if picked.has(page_start):
			var options=picked[page_start]
			assert(options.size()==2 and row[1] in options)
			record.append(options)
		rows.append(record)
		page_start+=1
	if phase!=g.phase:next_id=""
	phase=g.phase

func read_back():
	if not proof:return
	tree.physics_frame.disconnect(record_words)
	record_words()
	assert(picked.size()==choices and rows.size()==g.ui.history.size())
	var flags={}
	for id in ["seat_for","watch_time","rail_story","rail_wait","noon_voice","lab_copy","rain_reply","coach_case","coach_letter","coach_egg","pouch_sit","slate_keep","rain_beats","glass_path","fish_by","paw_mark","porchcat","pouch_way","pouch_route","returned_signal","recent_to","flight","north_cut","lane_reply","lane_beats","lane_round","patch_note","patch_rice","patch_light","patch_warm","town_reply","town_steps","town_heels","town_breeze","town_hop","town_lead","town_baskets","town_delivery","tile_first","tile_foam","tile_coin","tile_speed","pipe_kept","pipe_taps","pipe_later","field_petals","field_name","field_half","field_whisper","husk_to","husk_wave","husk_guard","husk_watch","husk_word","husk_time","fair_load","fair_spots","fair_keep","north_shift","north_remind","eve_message","wish","post","feast_luck","feast_tin","feast_lunch","mill_sets","mill_water","creek_way","creek_touch","creek_first","creek_leaf","creek_dog","creek_cross","porter_asked","porter_thread","porter_spare","porter_signed","batch_for","batch_gold","batch_piece","batch_knot","loft_exit","loft_page","loft_ate","bean_call","bean_share","bean_skin","bean_song","grove_game","grove_yield","grove_water","grove_share","sill_pair","dorm_ticket","wetwindow","photo_timer","gate_boat","gate_jar","gate_passes","photo_for","photo_spoken","photo_turn","photo_tabs","photo_pasted","peach_name","peach_served","peach_jar","peach_out","jar_mask","jar_seen"]:
		if g.read.has(id):flags[id]=g.read[id]
	if g.wish:flags.wish=g.wish
	for i in range(0,rows.size(),16):
		print("READ_ROWS ",JSON.stringify(rows.slice(i,i+16)))
	var title=("敲糖盘" if second else "举听筒") if g.ui.home.active else g.ui.epilogue
	print("READ_END ",JSON.stringify({"title":title,"family":g.ui.home.active,"heard":g.heard,"truth":g.truth,"flags":flags,"length":rows.size(),"choices":choices,"pages":previous_pages+g.saves.written}))

func key(code,on=true):
	var e=InputEventKey.new()
	e.keycode=code
	e.physical_keycode=code
	e.pressed=on
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func tap(code):
	key(code)
	key(code,false)

func fail(s):
	push_error(str("ROUTE FAILED ",s," at ",g.player.position," phase ",g.phase))
	tree.quit(2)

func market_day():
	assert(g.market.running and g.phase=="noontable" and not g.market.adult)
	var j=lamp_outcome()
	assert(g.projector.Rule.picked(g.read)==j)
	if j>=0:
		assert(g.ui.history.any(func(line):return line[1]==g.projector.MEETING[j][0].get_slice("|",1)))
		assert(g.ui.history.any(func(line):return line[1]==g.projector.IN_MAY[j][0].get_slice("|",1)))
	var alternate="--reverse-tape" in OS.get_cmdline_user_args()
	if alternate:
		if second:
			await walk(2598.459,2.043)
			await walk(2598.126,-1.087)
			await interact("stitching")
			assert(g.market.Work.pocket(g.read)=="page")
			await walk(2598.036,1.844)
		else:
			await walk(2600.023,1.844)
			await interact("sit_four")
			assert(g.market.Work.free_window(g.read.noon_seats))
			assert(g.read.noon_rank)
	if downstairs:
		await walk(2598.459,2.043)
		await walk(2598.127,-1.087)
		await interact("her_hands")
		await walk(2598.068,1.844)
	await walk(2601.806,1.825)
	if downstairs:
		await walk(2602.209,1.835)
		await interact("shift_book")
		assert(g.ui.history.any(func(row):return row[1]=="我认得了。兰兰。"))
		await walk(2601.806,1.825)
	await walk(2601.82,-1.622)
	var before_seat=g.read.get("noon_seats",[]).duplicate()
	var before_cloth=g.read.get("noon_stitch",PackedByteArray()).duplicate()
	await interact("take_watch")
	assert(g.phase=="watchdesk" and g.clocks.running and not g.market.running)
	if second and not alternate:
		await walk(3402.346,1.934)
		await interact("clock_door")
		assert(not g.read.has("watch_time"))
	else:
		await walk(3400.153,.562)
		await interact("watchdesk")
		var chosen=15 if second else (0 if alternate else -15)
		assert(g.read.watch_time==chosen and "take_watch" not in g.offered())
	assert(g.phase=="noontable" and g.market.running and not g.clocks.running)
	assert(g.read.get("noon_seats",[])==before_seat and g.read.get("noon_stitch",PackedByteArray())==before_cloth)
	print("WATCH_ROUTE_PASS ",g.read.get("watch_time","no pin"))
	await interact("noontable")
	var expect=("post" if alternate else "nap") if second else ("teach" if alternate else "carry")
	assert(g.market.Work.result(g.read)==expect)
	assert(not g.market.running)
	print("MAY_ROUTE_PASS ",expect)

func return_to_market():
	if second and not "--reverse-tape" in OS.get_cmdline_user_args():
		assert(g.read.noon_after=="send" and not g.market.running)
	else:
		assert(g.phase=="reopen" and g.market.adult and g.market.running)
		await walk(2598.334,1.865)
		await walk(2598.248,-.961)
		if lamp_outcome()>=0:
			await walk(2598.61,-1.317)
			await walk(2598.61,-2.162)
			await interact("window_today")
			assert(g.ui.history.any(func(row):return row[1]==g.projector.IN_JUNE[lamp_outcome()][0].get_slice("|",1)))
			await walk(2598.61,-1.367)
			await walk(2598.248,-.961)
		await interact("reopen")
		assert(g.read.noon_after==("pass" if second else "stay"))
		assert(g.ui.history.any(func(row):return row[1].contains("六点半，来人换班")))
	print("MAY_RETURN_PASS ",g.read.noon_after)

func garden_walk():
	var base=g.north.land.P.x
	await walk(base-6.341,-2.097)
	await walk(base-6.309,.217)
	await walk(base-4.628,.245)
	await interact("patch_cabbage")
	await walk(base-7.324,.219)
	await interact("patch_tomatoes")
	await walk(base-10.021,.166)
	await interact("patch_vine")
	await walk(base-10.613,.214)
	await interact("patch_tins")
	await walk(base-8.718,.221)
	await interact("patch_basket")
	assert(g.read.patch_note==("keep" if second else "post"))
	assert(g.north.land.beds.parts.BrownPacket.visible!=second)
	for part in g.north.land.beds.KEYS:assert(g.read[part]==(2 if second else 0))
	await walk(base-6.29,.186)
	await walk(base-6.308,-2.173)
	await walk(base-6.226,-3.181)
	await walk(base-3.663,-3.216)
	await interact("patch_crate")
	await interact("patch_stable")
	assert(g.read.patch_rice==(1 if second else 2) and g.read.patch_warm==("paw" if second else "flower"))
	assert(g.read.patch_light==(not second) and not g.read.has("patch_shell"))
	await walk(base-3.701,-4.831)
	await walk(base-6.271,-5.421)
	print("OLD_STABLE_PASS ",g.read.patch_warm," ",g.read.patch_light)
	print("BASKET_PASS ",g.read.patch_note)

func across_threshold():
	var base=g.north.P.x
	await walk(base-8.78,-6.32)
	await walk(base-8.767,-8.53)
	await walk(base-8.759,-11.873)
	assert(g.north.land.Blue.inside(g.player.position))
	await walk(base-11.667,-11.86)
	await interact("tile_crock")
	await interact("tile_hat")
	await walk(base-11.491,-11.471)
	await interact("tile_noodles")
	await walk(base-11.333,-12.937)
	await interact("tile_jar")
	await walk(base-11.238,-11.87)
	await walk(base-8.769,-11.871)
	await walk(base-8.447,-12.99)
	await interact("tile_clock")
	await interact("tile_fan")
	await walk(base-7.624,-11.652)
	await walk(base-7.24,-10.988)
	await walk(base-5.575,-10.976)
	await interact("tile_seeds")
	await interact("tile_elbow")
	assert(g.read.pipe_kept==("kite" if second else "cuff"))
	assert(g.read.pipe_taps.size()==(0 if second else 3))
	await interact("tile_bowl")
	assert(g.read.tile_first==("middle" if second else "rim") and g.read.tile_coin==("white" if second else "gold"))
	await walk(base-7.563,-10.971)
	await walk(base-8.762,-11.114)
	await walk(base-8.763,-8.311)
	await walk(base-8.46,-6.225)
	assert(not g.north.land.Blue.inside(g.player.position))
	await walk(base-6.271,-5.421)
	print("THRESHOLD_PASS ",g.read.tile_first," ",g.read.tile_coin)

func via_shop(quick):
	var x=g.studio.P.x
	if not quick:
		await walk(x-.277,.635)
		await interact("photo_camera")
		assert(g.read.photo_roll.size()==1)
		if downstairs and not second and not g.ui.home.active:
			for j in 3:await interact("photo_camera")
			assert(g.read.photo_roll.size()==3 and g.read.photo_spoken)
		for p in [[.04,2.873],[2.664,2.627],[4.41,1.914],[4.41,.301],[2.461,.311],[2.464,-1.724],[3.112,-2.625],[3.878,-2.611]]:await walk(x+p[0],p[1])
		await interact("photo_tray")
		await walk(x+4.116,-2.411)
		await interact("photo_clip")
		assert(g.read.photo_given==0 and g.read.photo_for==("glass" if second else "door"))
		for p in [[2.456,-1.657],[2.47,.309],[4.405,.306],[4.402,1.789],[2.068,2.441],[.413,2.661]]:await walk(x+p[0],p[1])
	await walk(x-1.957,2.935)
	await interact("studio")
	assert(g.peach.land.running and g.phase=="peachyard" and not g.studio.land.running)
	x=g.peach.P.x
	await walk(x-.129,3.336)
	if not quick:
		assert(g.peach.land.day==second)
		if second:assert(g.read.photo_pasted==("lean" if downstairs else "straight"))
		await walk(x-.39,-2.677)
		await interact("peach_curtain")
		await walk(x-1.862,-2.564)
		await interact("peach_album")
		if not second:
			await walk(x-2.66,-2.667)
			await interact("peach_mug")
		await walk(x-.702,-1.888)
		await walk(x-.59,.531)
		await walk(x+1.424,1.034)
		await interact("peach_bowls")
		await walk(x-.423,.584)
		await walk(x-.313,-1.371)
		await interact("peach_jar")
		await walk(x-.54,.524)
		await walk(x-.494,3.293)
		assert(g.read.peach_name==("mum" if second else "school") and g.read.peach_photo)
	await interact("peachyard")
	assert(g.read.peach_out and g.peach.land.running==g.ui.home.active)
	if g.ui.home.active:assert(g.ui.home.tail and g.phase=="peachyard")
	print("PEACH_ROUTE_PASS ",g.read.get("photo_for","bag")," ",g.read.get("peach_served","walk")," ",g.read.get("photo_pasted","-"))

func summer():
	assert(g.north.running and g.phase=="village")
	var base=g.north.land.P.x
	var short="--reverse-tape" in OS.get_cmdline_user_args()
	if not short:
		await walk(base+4.511,8.982)
		await interact("shoal")
		assert(g.read.north_fish>0)
	await walk(base+.199,8.45)
	await walk(base+.24,-4.302)
	await walk(base-.83,-5.414)
	await interact("village")
	assert(g.phase=="apricot" and g.north.land.unlocked)
	if not short:
		for i in 95:await tree.physics_frame
		await walk(base-4.728,-5.267)
		await interact("shells")
		assert(g.read.has("north_duet"))
		await walk(base-7.226,-5.417)
		await interact("sunshower")
		if g.ui.home.active:
			await walk(base-7.158,-7.077)
			await interact("video_call")
			await walk(base-7.179,-5.421)
		assert(g.read.north_bow and g.read.north_water==7)
		await garden_walk()
		await preload("res://tests/apricot_route.gd").visit(self)
		await across_threshold()
		await walk(base-3.71,-5.447)
		await walk(base-.069,-5.453)
	await walk(base-.358,-14.414)
	await interact("apricot")
	await walk(base-.433,-28.874)
	if not short:await interact("turnout")
	await walk(base-.431,-40.956)
	await walk(base+3.909,-41.978)
	await interact("hill")
	assert(not g.north.running and g.read.north_alone==short)
	assert(g.read.north_cut==("ridge" if short else "minnows"))
	print("NORTH_ROUTE_PASS ",g.read.north_cut," private=",short)

func fair_day(short):
	assert(g.phase=="oldfair" and g.fair.land.running)
	var x=g.fair.P.x
	await walk(x,6.826)
	if not short:
		await interact("fair_hang")
		await walk(x+.768,5.594)
		await walk(x+1.399,5.576)
		await interact("fair_pole")
		assert(g.read.fair_load==("two" if second else "even"))
		await walk(x+.148,5.24)
	await walk(x,-1.613)
	await walk(x+.083,-10.519)
	await walk(x,-14.94)
	if not short:
		await walk(x+1.571,-15.047)
		await interact("fair_light")
		assert(g.read.fair_keep==("nap" if second else "sis"))
	await walk(x+.609,-19.756)
	await interact("oldfair")
	assert(not g.fair.land.running and g.phase=="longstreet")
	print("FAIR_WALK_PASS short=",short," tin=",g.read.get("fair_keep","-"))

func walk_south(base,quick):
	# Reach the deep side of the courtyard from the same paving the cart stands on.
	await walk(base+.074,6.044)
	await walk(base+2.234,8.413)
	await interact("south_times")
	await walk(base+.085,8.561)
	await walk(base+.106,12.74)
	await interact("south_wall")
	await walk(base+.123,17.591)
	await walk(base+.216,18.34)
	await interact("south_chalk")
	assert(g.read.town_hop==(4 if second else 7))
	if quick and second:
		# Leave via the gate without helping either window. The letter should
		# still remember the room number, the ride must not invent a delivery.
		await walk(base+.122,15.285)
		await walk(base+.127,9.281)
		await walk(base+.131,5.476)
		assert(not g.read.has("town_baskets") and not g.read.has("town_delivery"))
		return
	await walk(base+5.414,18.34)
	await interact("south_basket")
	assert(g.read.town_baskets==([3,2] if second else [2,3]))
	assert(g.read.town_delivery==("wait" if second else "ahead"))
	await walk(base+4.045,17.518)
	await walk(base+4.076,14.061)
	await walk(base+4.313,12.736)
	await interact("south_buns")
	await walk(base+4.017,11.517)
	await walk(base+7.986,11.58)
	await interact("south_rabbit")
	await walk(base+4.011,11.699)
	await walk(base+4.008,9.084)
	await walk(base+4.061,5.555)
	print("FLOUR_WALK_PASS ",g.read.town_delivery)

func follow_stream():
	await interact("town_wait")
	await interact("town_sandal")
	assert(g.phase=="waterlane" and g.creek.land.running)
	var a=g.creek.P.x
	await walk(a+.14,8.675)
	await interact("creek_brick")
	if second:
		await walk(a+.69,7.724)
		await interact("creek_feed")
		await walk(a-.18,5.071)
		await walk(a-.133,1.553)
	else:
		await walk(a-1.388,7.311)
		await walk(a-1.795,6.809)
		await walk(a-1.884,4.187)
		await interact("creek_blue")
		await walk(a-1.79,1.556)
	await walk(a+.967,1.931)
	assert(g.read.creek_way==("food" if second else "cloth"))
	await interact("creek_earth")
	await walk(a-.513,-1.793)
	await walk(a-2.882,-2.444)
	await interact("creek_fish")
	assert(g.read.creek_touch==("sleeve" if second else "through"))
	await walk(a+4.353,-2.447)
	await interact("creek_leafboat")
	assert(g.read.creek_leaf==("keep" if second else "send"))
	await walk(a+6.877,-2.493)
	await interact("creek_pump")
	var ford=2.818 if second else .96
	await walk(a+ford,-2.536)
	await walk(a+ford,-7.146)
	assert(g.read.creek_cross==("wet" if second else "dry"))
	await walk(a+4.424,-7.682)
	await interact("creek_white")
	assert(g.read.creek_dog==("wait" if second else "call"))
	if second:
		await walk(a+4.282,-8.727)
		await interact("creek_bell")
		await walk(a+1.046,-8.846)
		await walk(a+.616,-10.513)
		await interact("creek_hill")
		await walk(a-.581,-8.956)
		await interact("creek_trees")
	await walk(a+.954,-7.149)
	await walk(a+.713,-1.041)
	await walk(a-.24,5.807)
	await walk(a+.554,10.399)
	await interact("waterlane")
	assert(g.phase=="longstreet" and g.town.lane.entered and g.girl.visible and not g.creek.land.running)
	print("CREEK_ROUTE_PASS ",g.read.creek_way," ",g.read.creek_leaf," ",g.read.creek_dog)

func first_batch():
	var t=g.town.P.x
	await walk(t-8.216,-3.736)
	await interact("town_alarm")
	var x=g.beans.P.x
	assert(g.phase=="beanmorning" and g.beans.land.running and not g.girl.visible and not g.town.lane.entered)
	assert(absf(g.eye.position.y-g.beans.land.EYE)<.025)
	await interact("bean_sandal")
	await interact("bean_lesson")
	await interact("bean_calendar")
	await walk(x+1.75,-8.604)
	await interact("bean_towel")
	await interact("bean_cloth")
	await walk(x+1.907,-7.678)
	await interact("bean_lid")
	await walk(x,-7.68)
	await walk(x,-5.322)
	await interact("bean_watch")
	await walk(x+.684,-4.156)
	await interact("bean_rock")
	await walk(x-1.638,-3.844)
	await interact("bean_heat")
	await interact("bean_drip")
	await walk(x+.265,-3.867)
	await walk(x+.066,-1.326)
	await walk(x-2.368,-1.066)
	await interact("bean_tape")
	await walk(x+.032,-1.35)
	await walk(x+1.819,-1.362)
	await interact("bean_pouch")
	await interact("bean_basin")
	assert(g.read.bean_share==("keep" if second else "nibble"))
	await interact("bean_songbook")
	assert(g.read.bean_song[0][0]==(0 if second else 4))
	await walk(x+.01,-1.414)
	await walk(x,2.144)
	await walk(x+1.886,1.876)
	await interact("bean_box")
	await walk(x-.332,2.281)
	await walk(x-4.481,3.446)
	await interact("bean_stem")
	await walk(x-1.504,2.282)
	await interact("beanmorning")
	assert(g.read.bean_call==("name" if second else "mum"))
	assert(g.phase=="longstreet" and g.town.lane.entered and not g.beans.land.running)
	assert(g.girl.visible and not g.read.has("bean_at"))
	await walk(t-8.264,-1.864)
	print("FIRST_BATCH_PASS ",g.read.bean_call," ",g.read.bean_share," ",g.read.bean_skin)

func town_walk(short):
	assert(g.phase=="longstreet" and g.town.lane.entered)
	var base=g.town.P.x
	await walk(base-9.36,2.22)
	if not short:
		await walk(base-9.36,-1.177)
		await interact("town_bowl")
		assert(g.read.town_music=="two")
		await walk(base-8.183,-1.955)
		await interact("town_vat")
		await first_batch()
		await walk(base-9.411,-1.037)
		await walk(base-9.371,2.34)
	await walk(base-2.573,2.54)
	if not short:
		await walk(base-2.569,-1.509)
		await interact("town_mould")
		assert(g.read.town_cake==(3 if second else 1))
		await walk(base-2.619,2.46)
	await walk_south(base,short)
	await walk(base+6.709,2.47)
	if not short:
		await walk(base+6.743,-1.345)
		await walk(base+8.793,-1.355)
		await interact("town_cactus")
		assert(g.read.town_reply==("pin" if second else "call"))
		await walk(base+6.718,-1.779)
		await walk(base+6.621,-5.052)
		await interact("town_doctor")
	else:
		await walk(base+6.729,-1.503)
		await walk(base+6.674,-5.143)
	await walk(base+5.632,-5.676)
	await walk(base+4.733,-5.661)
	await walk(base+4.231,-6.692)
	await interact("town_flags")
	assert(g.read.town_steps==("water" if second else "brick"))
	if not short:await follow_stream()
	await walk(base+4.733,-5.661)
	await walk(base+5.671,-5.654)
	await walk(base+6.641,-5.028)
	await walk(base+6.726,1.677)
	await walk(base+9.348,4.504)
	await walk(base+11.164,4.823)
	if second:
		await interact("longstreet")
		assert(g.phase=="longstreet" and g.town.lane.entered)
	await interact("longstreet")
	assert(not g.town.lane.entered)
	print("TOWN_WALK_PASS short=",short," flower=",g.read.get("town_reply","-"))

func snow_visit(quick):
	assert(g.eve.running and g.yard.land.outdoors and g.phase=="northyard")
	var x=g.yard.P.x
	if not quick:
		await walk(x-3.833,-7.521)
		await interact("yard_gate")
		await walk(x-3.087,-6.413)
		await walk(x-1.447,-6.404)
		await interact("yard_man")
	else:
		await walk(x-3.297,-6.177)
		await walk(x-1.762,-6.063)
	await walk(x-.193,-5.692)
	if not quick:await interact("yard_coal")
	await walk(x-.205,-3.794)
	await walk(x+2.223,-3.74)
	if not quick:
		await walk(x+5.971,-4.539)
		await interact("yard_play")
		await walk(x+2.203,-3.786)
		assert(g.read.yard_rows==3 and g.read.has("yard_word") and g.read.has("yard_hat") and g.read.has("yard_hits"))
	await interact("northyard")
	assert(g.eve.running and not g.yard.land.outdoors and g.phase=="snowcut")
	if not quick:
		await walk(x-.449,1.171)
		await interact("eve_tv")
		assert(g.read.yard_hush)

func eat_in_yard(quick):
	assert(g.eve.running and g.eve.lit and g.yard.land.outdoors and g.phase=="yardmeal")
	var x=g.yard.P.x
	if not quick:
		await walk(x+4.755,-5.781)
		await walk(x+5.941,-6.303)
		await interact("yard_spark")
		assert(g.read.yard_glow[0]==second)
		await walk(x+4.755,-5.781)
		await walk(x+2.199,-3.763)
		await walk(x-.021,-3.702)
		await walk(x-.076,-5.981)
		await walk(x-2.737,-6.087)
		await walk(x-3.349,-7.621)
		await interact("yard_shadow")
		await walk(x-3.51,-6.087)
		await walk(x-4.696,-4.732)
		await interact("yard_stew")
		assert(g.read.yard_bowls.size()==3)
		await walk(x-3.391,-5.635)
		await walk(x-.077,-5.725)
		await walk(x-.104,-3.772)
		await walk(x+2.185,-3.811)
	else:await interact("yard_bright")
	await interact("yardmeal")
	assert(g.phase=="midnight" and g.eve.running and g.reunion.land.root.visible)
	await walk(x+1.467,-.614)
	if not quick:await interact("feast_bowl")
	await walk(x+1.098,.683)
	if not quick:await interact("feast_leave")
	await walk(x+.62,1.117)
	await walk(x-.458,1.146)
	if not quick:
		await interact("feast_treat")
		assert(g.read.has("feast_luck") and g.read.has("feast_lunch") and g.read.feast_tin.size()==1)
	await interact("midnight")
	assert(not g.eve.running and not g.yard.land.outdoors and g.phase==("village" if g.ui.home.active else "exhibit"))
	print("YARD_ROUTE_PASS ",quick," ",g.read.get("yard_hat","no hat"))

func upper_walk():
	var x=g.field.P.x
	var nodes=g.field.land.up.NODES
	await walk(x-9.166,2.771)
	await interact("field_gap")
	for i in nodes.size():
		var pt=nodes[i]
		await walk(x+pt.x,pt.z)
		if i==2:await interact("field_wind")
	assert(absf(g.player.position.y-6.24)<.03)
	await walk(x-34.006,3.023)
	await walk(x-34.003,4.618)
	await interact("field_roofs")
	await walk(x-35.979,2.424)
	await interact("field_moss")
	await walk(x-36.529,1.667)
	if not second:await interact("field_glass")
	await walk(x-37.927,2.358)
	await interact("field_fruit")
	assert(g.read.field_name==("pocket" if second else "call") and g.read.field_petals==255)
	assert(g.dad.position.distance_to(g.field.P+g.field.land.up.DAD_UP)<.12)
	await walk(x-39.894,2.146)
	await walk(x-39.881,-.624)
	await interact("field_bough")
	await walk(x-39.912,2.405)
	await walk(x-36.515,2.434)
	if second:
		await walk(x-36.428,1.889)
		await interact("field_glass")
		await walk(x-36.515,2.434)
	for i in range(nodes.size()-1,-1,-1):
		var pt=nodes[i]
		await walk(x+pt.x,pt.z)
	await walk(x-9.046,2.771)
	await walk(x-3.243,3.043)
	assert(absf(g.player.position.y)<.014 and not g.field.land.up.over)
	print("UPPER_WALK_PASS ",g.read.field_name)

func yard_night(x):
	await walk(x-4.611,-5.362)
	await walk(x-4.285,-3.947)
	await interact("shade_deck")
	assert(g.late_summer.land.active and g.phase=="homebus")
	await walk(x-5.048,-4.192)
	await interact("shade_cards")
	assert(g.read.husk_guard==("me" if second else "she"))
	await walk(x-5.159,-3.446)
	await walk(x-6.672,-3.566)
	await interact("shade_bean")
	await walk(x-7.687,-3.373)
	await interact("shade_cot")
	assert(g.read.husk_word==("ours" if second else "next"))
	await walk(x-5.083,-3.464)
	await walk(x-4.225,-5.298)
	await interact("shade_exit")
	assert(not g.late_summer.land.active and not g.read.husk_dark and g.phase=="homebus")
	await walk(x-3.851,-5.37)

func autumn_field(short):
	assert(g.phase=="backhill" and g.field.land.running)
	var x=g.field.P.x
	if not short:
		await walk(x-3.24,3.023)
		await interact("field_furrow")
		assert(g.read.field_loam&g.field.game.MARBLE)
		await upper_walk()
		await walk(x-1.67,2.235)
		await walk(x-1.712,-2.23)
		await walk(x-7.23,-3.107)
		await interact("field_coals")
		assert(g.read.field_half==("her" if second else "him"))
		await walk(x-6.265,-3.103)
		await walk(x-6.213,-5.36)
		await interact("field_dad")
	else:
		await walk(x+1.847,2.499)
		await walk(x+7.574,2.517)
		await interact("field_shoe")
		assert(g.read.has("field_goose"))
		await walk(x+4.559,-1.687)
		await interact("field_berry")
		assert(g.read.field_sour)
		await walk(x+1.789,-1.708)
	await walk(x+.825,-6.557)
	await interact("backhill")
	assert(g.phase=="homebus" and g.north.running and g.north.land.supper.root.visible)
	x=g.north.land.P.x
	if not short:
		await walk(x-4.637,-5.351)
		await walk(x-4.632,-7.179)
		await interact("husk_seeds")
		assert(g.read.husk_to==("home" if second else "her"))
		if g.ui.home.active and not second:
			await walk(x-4.421,-8.183)
			await interact("husk_grate")
		await walk(x-4.669,-5.354)
		if g.ui.home.active and second:
			await walk(x-7.795,-5.363)
			await walk(x-7.771,-7.143)
			await interact("husk_dial")
			await walk(x-7.79,-5.367)
		await yard_night(x)
		await walk(x-.779,-5.418)
		await interact("creek_gran")
		assert(g.read.creek_first==("sold" if second else "borrow"))
		await interact("creek_gran")
		assert(g.read.creek_sold and g.read.creek_borrow and "creek_gran" not in g.offered())
		if g.ui.home.active:
			await walk(x-.772,-5.336)
			await interact("husk_step")
		await walk(x-.438,-5.353)
	if not short:
		await walk(x-.687,2.799)
		await interact("husk_ledge")
	await walk(x-.846,8.861)
	await walk(x-.273,12.536)
	await walk(x-1.013,14.806)
	await interact("homebus")
	if g.ui.home.active:
		assert(g.ui.home.tail and not g.dorm.running and g.phase=="homebus")
	else:
		assert(g.studio.land.running and g.phase=="studio" and not g.north.running)
		await via_shop(short)
		assert(g.dorm.running and g.phase=="dorm" and not g.field.land.running and not g.town.lane.entered and not g.studio.land.running)
	assert(g.supper.window.in_seat==g.ui.home.active and g.read.husk_wave==("shut" if second else "both" if short else "me"))
	if not short:assert(g.ui.history.any(func(row):return row[1].begins_with("你兜漏了。")))
	if not short:
		assert(g.read.field_shared and g.read.has("field_whisper")==(not second))
		assert(g.ui.history.any(func(row):return row[1].contains("小板凳？"))==(not second))
	print("FIELD_WALK_PASS short=",short," shared=",g.read.get("field_half","-"))

func cycling(returning):
	var sat=g.saturday
	if not sat.mounted or sat.back!=returning:
		fail("bicycle not ready")
		return
	if not returning:
		# Real inputs, without moving the player or bypassing the rider in code.
		key(KEY_W)
		key(KEY_A)
		for frame in 47: await tree.physics_frame
		key(KEY_A,false)
		assert(sat.offset<1.06)
		tap(KEY_SPACE)
		for frame in 13: await tree.physics_frame
		if not second: tap(KEY_SPACE)
		assert(g.read.has("bell_twice")==(not second))
		tap(KEY_H)
		assert(g.ui.bike_help>0.)
		key(KEY_W,false)
		key(KEY_S)
		for frame in 31: await tree.physics_frame
		assert(sat.pace<.15)
		key(KEY_S,false)
		tap(KEY_ESCAPE)
		var z=g.player.position.z
		assert(tree.paused)
		tap(KEY_E)
		assert(g.player.position.z==z and not sat.auto_ride)
		tap(KEY_ESCAPE)
	if returning and not second:tap(KEY_F)
	if returning and second: key(KEY_W)
	else: tap(KEY_E)
	for j in 1320:
		if not sat.mounted: break
		await tree.physics_frame
	if returning and second: key(KEY_W,false)
	if sat.mounted:
		fail("cycle timeout")
		return
	for j in 25:
		await tree.physics_frame
		while g.locked: await tree.physics_frame
		if g.ui.caption=="": break
		tap(KEY_E)
	assert(g.phase==(("snack" if second else "dub") if returning else "palace"))
	assert(is_zero_approx(g.eye.rotation.y) and is_zero_approx(g.eye.rotation.z))
	print("RIDE_OK ",returning," m=",sat.travelled)
func draw_test():
	var page=g.saturday.sketch
	var center=g.eye.unproject_position(page.pane.global_position)
	var btn=InputEventMouseButton.new()
	btn.button_index=MOUSE_BUTTON_LEFT
	btn.pressed=true
	btn.position=center
	g._input(btn)
	var motion=InputEventMouseMotion.new()
	motion.position=center+Vector2(42,-34)
	motion.button_mask=MOUSE_BUTTON_MASK_LEFT
	g._input(motion)
	btn.pressed=false
	g._input(btn)
	assert(page.dirty and not page.pixels.is_invisible())
	btn.pressed=true
	btn.button_index=MOUSE_BUTTON_RIGHT
	g._input(btn)
	assert(page.pixels.is_invisible())
	tap(KEY_ESCAPE)
	tap(KEY_E)
	assert(page.drawing and tree.paused)
	tap(KEY_ESCAPE)
	if not second: tap(KEY_SPACE)
	tap(KEY_E)
	assert(g.read.has("charcoal") and g.read.charcoal.size()>1200)
	assert(g.read.has("drawing_pose")==(not second))
	print("DRAW_OK ",g.read.charcoal.size())

# An opt-in film takes three real states from the same run. The regular
# checkpoint and the player's bookmarks never supply or receive these files.
func take_for_window():
	if not "--seat-takes" in OS.get_cmdline_user_args():return
	assert(downstairs and not second and g.saves.prefix.begins_with("user://afterclass06_test_story_"))
	var path=g.saves.prefix+"window_"+g.phase+".dat"
	var saved=g.saves.Record.write(path,g.saves.snapshot(g),false)
	assert(saved)
	print("WINDOW_STOP ",g.phase," ",g.ui.history.size())

func walk(x,z,height=null):
	var target=Vector3(x,g.player.position.y if g.phase in ["stop","alight","stand"] else 0.,z)
	if height!=null:target.y=height
	if g.north.running:target.y=g.north.land.height(z,x-g.north.P.x)
	if g.fair.land.running:target.y=g.fair.land.height(z)
	if g.field.land.running:target.y=g.field.land.up.height(x-g.field.P.x)
	var frames=0
	key(KEY_W)
	var restored=false
	while g.player.position.distance_to(target)>.144:
		# The OS can clear all held keys when another test window opens.
		# Restore only a released W, once. Do not change collision or speed.
		if frames>0 and not restored and not Input.is_physical_key_pressed(KEY_W):
			restored=true
			key(KEY_W)
			print("WALK_REPRESS ",g.phase," ",frames," ",g.player.position)
		var v=target-g.player.position
		g.player.rotation.y=atan2(-v.x,-v.z)
		await tree.physics_frame
		frames+=1
		if frames>620:
			if g.north.running:
				var path=g.north.land.companion
				print("Alley companion ",g.girl.position," aiming for ",path.aim," aside ",path.yield_spot," time ",path.passing," velocity ",g.player.velocity)
			if g.town.lane.entered:
				var feet=g.town.lane.companion
				print("Street companion ",g.girl.position," aiming for ",feet.aim," aside ",feet.yield_spot," time ",feet.passing," velocity ",g.player.velocity)
			print("WALK_STALLED w=",Input.is_physical_key_pressed(KEY_W)," vel=",g.player.velocity," collisions=",g.player.get_slide_collision_count()," focusing=",g.focusing," locked=",g.locked," game=",g.ui.game!=null," caption=",g.ui.caption)
			key(KEY_W,false)
			fail(target)
			return
	key(KEY_W,false)
	for i in 11: await tree.physics_frame
	if g.player.position.distance_to(target)>.2: fail(["Overshoot",target])

func move_seat(destination):
	var a=g.visitor
	g.eye.rotation.x=.0
	g.player.rotation.y=.0
	for j in 235:
		await tree.physics_frame
		if a.chair.position.distance_to(g.player.position)<1.96:break
	var p=a.chair.position+Vector3.UP*.6-g.eye.global_position
	g.player.rotation.y=atan2(-p.x,-p.z)
	g.eye.rotation.x=atan2(p.y,Vector2(p.x,p.z).length())
	for j in 7:await tree.physics_frame
	assert(a.prompt)
	tap(KEY_E)
	assert(a.carrying)
	if destination=="door":
		await walk(60.,-8.574)
		await walk(61.52,-9.091)
		await walk(61.65,-12.51)
	var delta=a.PLACES[destination]-g.player.position
	g.player.rotation.y=atan2(-delta.x,-delta.z)
	g.eye.rotation.x=-.56
	for j in 4:await tree.physics_frame
	assert(a.prompt and a.destination(g)==destination)
	tap(KEY_E)
	for j in 290:
		await tree.physics_frame
		if g.locked:continue
		if g.ui.caption=="":break
		tap(KEY_E)
	for i in 37:await tree.physics_frame
	assert(not a.carrying and not g.locked and not g.focusing and a.placed==destination and g.ui.caption=="")
	assert(g.saves.read_page("roll").read.seat_for==destination)
	print("SEAT_PASS ",destination," ",40+a.current)
	if destination=="door":
		await walk(61.52,-9.091)
		await walk(60.,-8.574)

func perform(kind):
	var held=kind=="tape" and not second
	tap(KEY_ESCAPE)
	assert(tree.paused and g.touch.mode==kind)
	tap(KEY_E)
	assert(not g.touch.helping)
	tap(KEY_ESCAPE)
	if kind=="board":
		var button=InputEventMouseButton.new()
		button.pressed=true
		button.button_index=MOUSE_BUTTON_LEFT
		button.position=g.eye.unproject_position(Vector3(-1.261,1.917,-4.701))
		g._input(button)
		var motion=InputEventMouseMotion.new()
		motion.button_mask=MOUSE_BUTTON_MASK_LEFT
		motion.position=g.eye.unproject_position(Vector3(1.289,1.917,-4.701))
		g._input(motion)
		assert(g.touch.strikes.size()>=11)
	elif held: key(KEY_A)
	if not held: tap(KEY_E)
	for frame in 296:
		await tree.physics_frame
		if g.touch.mode=="": break
	if held: key(KEY_A,false)
	if g.touch.mode!="": fail(["unfinished action",kind])
	print("ACTION_OK ",kind)

func knots():
	tap(KEY_ESCAPE)
	assert(tree.paused)
	tap(KEY_E)
	assert(not g.snow.auto_pull)
	tap(KEY_ESCAPE)
	if second: tap(KEY_E)
	else:
		var ev=InputEventMouseMotion.new()
		ev.button_mask=MOUSE_BUTTON_MASK_LEFT
		ev.relative=Vector2(-168,7)
		g._input(ev)
		assert(g.snow.pull>.5 and g.snow.pull<.7)
		key(KEY_A)
	for j in 131:
		await tree.physics_frame
		if not g.snow.tying: break
	if not second: key(KEY_A,false)
	assert(not g.snow.tying and not g.ui.hands and g.snow.foam.visible)
	assert(g.snow.ties[1].visible and g.snow.ties[1].position.is_equal_approx(Vector3.ZERO))
	print("KNOT_OK ",g.snow.walked)

func snow_walk():
	await walk(30.496,2.07)
	await interact("father")
	assert(g.phase=="saddle" and g.snow.moving and not g.snow.foam.visible)
	await walk(30.643,.955)
	for j in 130:await tree.physics_frame
	var previous=g.dad.position
	tap(KEY_ESCAPE)
	for j in 10:await tree.physics_frame
	assert(g.dad.position==previous)
	tap(KEY_ESCAPE)
	await walk(30.655,-1.128)
	for i in 130:
		await tree.physics_frame
		if g.snow.stopped:break
	assert(g.snow.stopped and g.snow.walked>=2.94 and absf(g.dad.position.z-g.snow.REST_Z)<.01)
	assert(absf(g.snow.rims[0].rotation.x)>.1)
	await interact("saddle")
	assert(g.snow.rolling and not g.snow.stopped and g.phase=="gate")
	await walk(30,-5.5)
	for i in 150:
		await tree.physics_frame
		if g.snow.stopped:break
	assert(g.snow.stopped and g.snow.walked>6.51)
	await interact("gate")
	assert(not g.snow.rolling and not g.snow.cycle.is_visible_in_tree())
	print("GATE_OK ",g.snow.walked)

func notes(after):
	var j=g.ui.journal
	var at=g.player.position
	var old=g.phase
	var count=g.ui.history.size()
	tap(KEY_B)
	assert(j.opened and tree.paused and not g.ui.log_open)
	var size=j.entries.size()
	var last=j.cursor
	assert(last==size-1 and size>1)
	if after:
		assert(j.art and j.art.get_image().save_png_to_buffer()==g.read.charcoal)
		assert(j.entries.any(func(a):return a[5]=="tape")!=downstairs)
		assert(j.entries.any(func(a):return a[5]=="register")==downstairs)
		assert(j.entries.any(func(a):return a[5]=="wool")==downstairs)
		assert(j.entries.any(func(a):return a[0]=="原带")==(g.heard and not downstairs))
		assert(j.entries.any(func(e):return e[5]=="byline"))
		assert(j.entries.any(func(e):return e[5]=="receipt_cat")==g.read.has("paw_mark"))
		assert(j.entries.any(func(e):return e[5]=="lamp")==g.read.has("glass_path"))
		assert(j.entries.any(func(e):return e[5]=="rain")==g.read.has("rain_reply"))
		assert(j.entries.any(func(e):return e[5]=="journey")==g.read.has("coach_case"))
		assert(j.entries.any(func(e):return e[5]=="addressed")==g.read.has("coach_letter"))
		if g.read.has("class_print"):assert(j.photo and j.photo.get_image().get_data()==g.read.class_print)
	else:
		assert(j.entries[last][5]=="keyboard" and j.entries.any(func(e):return e[5]=="caps") and j.photo==null and j.art==null)
	tap(KEY_A)
	assert(j.cursor==last-1)
	tap(KEY_HOME)
	assert(j.cursor==0)
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.position=g.ui.size*.5+j.SHIFT+j.row(1).get_center()
	event.pressed=true
	g._input(event)
	assert(j.cursor==1)
	event.button_index=MOUSE_BUTTON_WHEEL_UP
	g._input(event)
	assert(j.cursor==0)
	tap(KEY_END)
	assert(j.cursor==last)
	tap(KEY_ESCAPE)
	assert(not j.opened and not tree.paused)
	assert(g.phase==old and g.player.position==at and count==g.ui.history.size())
	print("NOTES_OK ",size)

func lamp_outcome():
	var other="--reverse-tape" in OS.get_cmdline_user_args()
	return (2 if other else -1) if second else int(other)

func project(v):
	var tag=lamp_outcome()
	for page in 3:
		assert(v.page==page and v.path.end==-1)
		for n in 9:
			if v.path.end==(tag if page==2 else 0):break
			tap(KEY_H)
		for k in 157:
			if v.settled:break
			await tree.physics_frame
		assert(v.path.end==(tag if page==2 else 0))
		tap(KEY_E)
		if page==1:
			assert(v.accuse>=.0)
			for ticks in 77:await tree.physics_frame
			tap(KEY_F)
			for ticks in 27:await tree.physics_frame
	for k in 82:
		if not g.ui.game:break
		await tree.physics_frame
	assert(not g.ui.game and v.Rule.picked(g.read)==tag)
	print("PROJECTOR_OK ",tag)

func small_game():
	var v=g.ui.game
	tap(KEY_ESCAPE)
	assert(tree.paused and v==g.ui.game)
	tap(KEY_E)
	tap(KEY_ESCAPE)
	if v==g.studio.camera:
		if not second and not v.spare:
			tap(KEY_F)
			if v.album.size()==2:tap(KEY_TAB)
		elif downstairs and not v.spare:tap(KEY_TAB)
		tap(KEY_SPACE)
		for j in 96:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game)
		return
	if v==g.studio.wet:
		if v.roll.size()==3:tap(KEY_TAB)
		tap(KEY_SPACE)
		for j in 827:
			if v.visible():break
			await tree.physics_frame
		assert(v.visible())
		tap(KEY_E)
		return
	if v==g.studio.paste:
		for j in 4:
			tap(KEY_SPACE)
			for k in 19:await tree.physics_frame
		for j in 75:await tree.physics_frame
		tap(KEY_RIGHT if downstairs else KEY_F)
		tap(KEY_E)
		return
	if v==g.peach.dishes:
		if not second:
			if downstairs:tap(KEY_TAB)
			tap(KEY_SPACE)
			tap(KEY_UP)
			tap(KEY_SPACE)
		elif not downstairs:
			tap(KEY_SPACE)
			tap(KEY_LEFT)
			tap(KEY_SPACE)
		tap(KEY_E)
		return
	if v==g.batch.bake:
		tap(KEY_F)
		for j in 602:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game and v.result(g.read.batch_gold)=="both")
		return
	if v==g.batch.tie:
		tap(KEY_F)
		for j in 258:
			if v.thread==4:break
			await tree.physics_frame
		assert(v.thread==4)
		if not second:tap(KEY_F)
		for j in 31:await tree.physics_frame
		tap(KEY_E)
		for j in 149:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game and g.read.batch_knot==("top" if second else "bottom"))
		return
	if v==g.batch.halves:
		tap(KEY_DOWN if second else KEY_LEFT)
		tap(KEY_E)
		for j in 215:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game and g.read.batch_piece==("paper" if second else "hers"))
		return
	if v==g.orchard.jug:
		tap(KEY_F)
		for i in range(1021):
			if v.bank.sip>=(1 if second else v.Bank.COUNT):break
			await tree.physics_frame
		assert(v.bank.sip>0)
		for j in 21:await tree.physics_frame
		tap(KEY_SPACE)
		for i in 188:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game and g.read.grove_water==(1 if second else v.Bank.COUNT))
		return
	if v==g.orchard.coat:
		if not second:tap(KEY_F)
		for j in 892:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game and g.read.grove_yield.count(true)==(2 if second else 5))
		return
	if v==g.orchard.pits:
		for j in 3:
			if not g.ui.game:break
			if not second:tap(KEY_F)
			else:
				for i in 32:tap(KEY_DOWN)
			tap(KEY_SPACE)
			for i in 296:
				if not g.ui.game or (not v.done() and not v.rules.moving and v.moves.size()%2==0):break
				await tree.physics_frame
		assert(not g.ui.game and g.read.grove_game==("red" if second else "both"))
		return
	if v==g.beans.peel:
		if second:tap(KEY_F)
		else:key(KEY_SPACE)
		for j in 253:
			if not g.ui.game:break
			await tree.physics_frame
		if not second:key(KEY_SPACE,false)
		assert(not g.ui.game and g.read.bean_skin==("middle" if second else "edge"))
		assert(g.ui.options.is_empty() and g.ui.who=="陈小满")
		return
	if v==g.beans.leaves:
		for k in ([KEY_1,KEY_2,KEY_3] if second else [KEY_5,KEY_2,KEY_4,KEY_5]):
			tap(k)
			for j in 11:await tree.physics_frame
		tap(KEY_E)
		for j in 377:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game and g.read.has("bean_song"))
		return
	if v==g.loft.pear:
		tap(KEY_2)
		tap(KEY_F)
		for j in 379:
			if not g.ui.game:break
			await tree.physics_frame
		assert(g.read.loft_ate==1 and not g.ui.game)
		return
	if v==g.loft.tale:
		for j in 3:
			tap(KEY_2 if (j==1)!=second else KEY_1)
			tap(KEY_E)
		tap(KEY_ENTER)
		assert(g.read.has("loft_page") and not g.ui.game)
		return
	if v==g.creek.hands:
		if second:tap(KEY_F)
		else:
			key(KEY_SPACE)
			for k in 207:
				if v.state=="here":break
				await tree.physics_frame
			assert(v.state=="here")
			key(KEY_SPACE,false)
		for k in 366:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game and g.read.creek_touch==("sleeve" if second else "through"))
		return
	if v==g.creek.game:
		tap(KEY_F)
		for j in 427:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game and g.read.creek_boat)
		return
	if v==g.porter.hands:
		tap(KEY_SPACE)
		for i in 535:
			if v.spare:break
			await tree.physics_frame
		assert(v.spare)
		tap(KEY_E)
		return
	if v==g.porter.wool:
		tap(KEY_F)
		for i in 1320:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game and g.read.porter_loops==12)
		return
	if v==g.reunion.game:
		if v.playing=="tin":
			tap(KEY_2 if second else KEY_1)
			tap(KEY_E)
			tap(KEY_3 if second else KEY_2)
		else:
			tap(KEY_F)
			for i in 82:await tree.physics_frame
			assert(v.found)
			tap(KEY_E)
		return
	if v==g.town.south.hop:
		tap(KEY_4 if second else KEY_7)
		tap(KEY_F)
		for j in 650:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game and g.read.town_help)
		return
	if v==g.town.south.lift:
		if second:
			tap(KEY_3)
			for i in 470:
				await tree.physics_frame
				if v.seen and not v.waiting:break
			assert(v.seen==[3] and not v.waiting)
		tap(KEY_F)
		for j in 1130:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game and g.read.town_baskets.size()==2)
		return
	if v==g.town.flags:
		for i in 3:
			tap(KEY_F if second or i==1 else KEY_E)
			for j in 223:await tree.physics_frame
			assert(v.phase=="answer" and v.index==i)
			tap(KEY_E)
		assert(not g.ui.game and g.read.town_heels==(0 if second else 5))
		return
	if v==g.town.ride:
		var short="--reverse-tape" in OS.get_cmdline_user_args()
		if short:
			if not second:key(KEY_D)
		elif second:tap(KEY_F)
		if not (second and short):
			key(KEY_E)
			for j in 147:await tree.physics_frame
			key(KEY_E,false)
			key(KEY_D,false)
		tap(KEY_X)
		assert(not g.ui.game and g.read.town_breeze==(("quiet" if second else "wake") if short else ("pair" if second else "canopy")))
		return
	if v==g.late_summer.cards:
		var count=0
		for j in 733:
			if v.stage=="pick":
				# Deterministic hands in both proof runs even after a shuffle.
				var value=0 if second and count==0 else count+1-int(second)
				for k in 6:
					if v.rank(v.available()[v.choose])==value:break
					tap(KEY_RIGHT)
				assert(v.rank(v.available()[v.choose])==value)
				tap(KEY_E)
				count+=1
			elif v.stage=="done" and v.elapsed>.267:
				tap(KEY_E)
				break
			elif v.stage=="open" and v.elapsed<1.5:tap(KEY_E)
			await tree.physics_frame
		assert(not g.ui.game and count==5+int(second))
		return
	if v==g.late_summer.watch:
		if second:tap(KEY_LEFT)
		elif g.ui.home.active:tap(KEY_RIGHT)
		key(KEY_SPACE)
		for i in (122 if second or g.ui.home.active else 322):await tree.physics_frame
		key(KEY_SPACE,false)
		tap(KEY_E)
		for i in 236:
			if v.phase=="review":break
			await tree.physics_frame
		tap(KEY_E)
		assert(not g.ui.game and g.read.husk_watch==("chair" if second else "roof" if g.ui.home.active else "flowers"))
		return
	if v==g.supper.window:
		if not v.sailing:
			if second:tap(KEY_X)
			elif "--reverse-tape" in OS.get_cmdline_user_args():tap(KEY_F)
			else:key(KEY_E)
		for j in 241:
			if not g.ui.game:break
			await tree.physics_frame
		key(KEY_E,false)
		assert(not g.ui.game and g.read.has("husk_wave"))
		return
	if v==g.supper.game:
		tap(KEY_E)
		tap(KEY_F)
		tap(KEY_E)
		assert(not g.ui.game and g.read.husk_trace.count(1)>0)
		return
	if v==g.pantry.spring:
		if second:
			for j in 4:tap(KEY_TAB)
			for j in 38:await tree.physics_frame
		else:
			for n in [12,23,9]:
				tap(KEY_SPACE)
				for j in n:await tree.physics_frame
		tap(KEY_E)
		for i in 70:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game)
		return
	if v==g.pantry.game:
		if v.mode=="water":
			if second:tap(KEY_RIGHT)
			tap(KEY_F)
			for i in 88:await tree.physics_frame
		else:
			key(KEY_E if second else KEY_A)
			for i in 182:
				if v.mode=="cover":break
				await tree.physics_frame
			key(KEY_E if second else KEY_A,false)
			assert(v.mode=="cover")
			tap(KEY_F)
			for i in 9:await tree.physics_frame
			tap(KEY_E)
			for i in 42:await tree.physics_frame
			assert(v.mode=="choose")
			if not second:tap(KEY_LEFT)
			tap(KEY_E)
			for i in 76:await tree.physics_frame
		assert(not g.ui.game)
		return
	if v==g.garden.hatch:
		for i in (1 if second else 2):
			if i:tap(KEY_LEFT)
			tap(KEY_SPACE)
			for j in 240:
				await tree.physics_frame
				if v.phase=="offer":break
			assert(v.fed==i+1)
		tap(KEY_E)
		if not second:
			tap(KEY_F)
			for j in 59:await tree.physics_frame
			assert(v.traced)
		tap(KEY_E)
		if second:tap(KEY_LEFT)
		tap(KEY_E)
		for i in 72:await tree.physics_frame
		assert(v.phase=="listen")
		tap(KEY_E)
		return
	if v==g.garden.phone:
		key(KEY_RIGHT)
		for j in 151:await tree.physics_frame
		key(KEY_RIGHT,false)
		assert(v.phase=="say")
		for k in (3 if second else 1):tap(KEY_E)
		tap(KEY_ENTER)
		for j in 190:await tree.physics_frame
		assert(not g.ui.game and g.read.patch_taps==(3 if second else 1))
		return
	if v==g.garden.game:
		tap(KEY_RIGHT if second else KEY_LEFT)
		tap(KEY_E)
		tap(KEY_F)
		for j in 75:await tree.physics_frame
		tap(KEY_E)
		assert(not g.ui.game)
		return
	if v==g.fair.game:
		if v.mode=="hangup":
			if second:tap(KEY_F)
			else:
				tap(KEY_D)
				tap(KEY_D)
				tap(KEY_W)
				tap(KEY_D)
				for i in 35:await tree.physics_frame
				tap(KEY_E)
		else:
			tap(KEY_F)
			for i in 147:
				if not g.ui.game:break
				await tree.physics_frame
		assert(not g.ui.game)
		return
	if v==g.field.upper.game:
		if second:tap(KEY_F)
		else:
			for j in 8:
				tap(KEY_E)
				for k in 12:await tree.physics_frame
		for i in 306:
			if v.opened and v.done>.388:break
			await tree.physics_frame
		assert(v.opened and v.mask==255)
		tap(KEY_E)
		assert(not g.ui.game)
		return
	if v==g.field.game:
		if v.mode=="dig":
			tap(KEY_E)
			tap(KEY_RIGHT)
			tap(KEY_SPACE)
			for j in 62:await tree.physics_frame
			assert(v.lifted(2))
			tap(KEY_F)
		else:
			tap(KEY_F)
			for j in 420:
				if v.stage=="crack":break
				await tree.physics_frame
			assert(v.stage=="crack")
			key(KEY_SPACE,true)
			for j in 144:await tree.physics_frame
			key(KEY_SPACE,false)
			assert(v.stage=="split")
			tap(KEY_E)
		assert(not g.ui.game)
		return
	if v==g.town.game:
		if v.mode=="drip":
			tap(KEY_F)
		else:
			tap(KEY_A if second else KEY_D)
			tap(KEY_E)
		for frame in 750:
			await tree.physics_frame
			if v.stage in ["knock","pass"]:tap(KEY_E)
			if v.stage=="both" and v.clock>.5:break
		assert(v.stage=="both")
		tap(KEY_E)
		assert(not g.ui.game)
		return
	if v==g.folio.game:
		var pick=lamp_outcome()
		assert(pick>=0)
		tap(KEY_1+pick)
		tap(KEY_E)
		tap(KEY_3-pick)
		tap(KEY_E)
		assert(v.playing)
		tap(KEY_E)
		tap(KEY_E)
		assert(not g.ui.game and g.folio.later(g.read)==g.folio.NOTES[pick][2-pick])
		return
	if v==g.station:
		for i in 140:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game)
		return
	if v in [g.station.bag,g.station.letter]:
		if second:
			tap(KEY_1)
			tap(KEY_2)
			tap(KEY_4)
		else:
			tap(KEY_2)
			tap(KEY_R)
			tap(KEY_SPACE)
		tap(KEY_F)
		if not second:tap(KEY_5)
		tap(KEY_E)
		for i in 92:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game)
		return
	if v==g.magazine.game:
		var n=lamp_outcome()
		for edge in [[1,15,2,4,14,3,8],[1,2,3],[1,15,2,4,3,8]][n]:
			assert(not v.rules.turn and v.rules.available(edge))
			for t in 18:
				if v.focus==edge:break
				tap(KEY_TAB)
			assert(v.focus==edge)
			tap(KEY_SPACE)
			for i in 530:
				if v.writing<0 and (v.rules.prize()>=0 or not v.rules.turn):break
				await tree.physics_frame
		assert(v.rules.prize()==n)
		tap(KEY_E)
		assert(not g.ui.game and g.read.fish_by==n)
		return
	if v==g.magazine.slip:
		var n=lamp_outcome()
		tap(KEY_1+n)
		tap(KEY_F)
		for i in 101:await tree.physics_frame
		tap(KEY_E)
		assert(not g.ui.game and g.read.paw_mark==n)
		return
	if v==g.projector.game:
		await project(v)
		return
	if v==g.drizzle.game:
		if second:
			key(KEY_W)
			for tick in 529:
				if v.point>9.7:break
				await tree.physics_frame
			key(KEY_W,false)
			for tick in 366:
				if v.mode==v.PLAY:break
				await tree.physics_frame
			assert(v.mode==v.PLAY)
			for n in v.Drops.CALL:tap(KEY_1+n)
			for tick in 196:
				if v.mode==v.AGAIN:break
				await tree.physics_frame
			assert(v.mode==v.AGAIN)
			tap(KEY_W)
			for tick in 85:
				if v.mode==v.ROAD:break
				await tree.physics_frame
		tap(KEY_E)
		for tick in 1402:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game)
		return
	if v==g.clocks.game:
		if second:tap(KEY_F)
		else:
			for j in 3:tap(KEY_DOWN)
		for tick in 245:
			if v.dial:break
			await tree.physics_frame
		assert(v.dial and v.passed)
		if second:tap(KEY_RIGHT)
		elif not "--reverse-tape" in OS.get_cmdline_user_args():tap(KEY_LEFT)
		tap(KEY_E)
		assert(not g.ui.game)
		return
	if v==g.lab.sample:
		if second:
			tap(KEY_RIGHT)
			tap(KEY_RIGHT)
		elif not "--reverse-tape" in OS.get_cmdline_user_args():tap(KEY_ENTER)
		tap(KEY_E)
		assert(g.read.has("lab_space"))
		return
	if v==g.lab.game:
		var extra="--reverse-tape" in OS.get_cmdline_user_args()
		if not second:
			if extra:tap(KEY_X)
			else:
				for keycode in [KEY_W,KEY_W,KEY_W,KEY_W,KEY_W,KEY_LEFT]:tap(keycode)
				tap(KEY_E)
		else:
			var route=v.Way
			for d in route.solve(0,v.p):tap(v.KEYS[d][0])
			tap(KEY_E)
			if not extra:
				for d in route.solve(1,v.p,true):tap(v.KEYS[d][0])
				tap(KEY_E)
			else:tap(KEY_X)
		assert(not g.ui.game)
		return
	if v==g.market.table:
		if v.mode=="chairs":
			for k in [KEY_F,KEY_Z,KEY_RIGHT,KEY_SPACE,KEY_RIGHT,KEY_SPACE]:tap(k)
			assert(v.draft==[3,2,5,0])
		else:
			assert(v.mode=="sew")
			tap(KEY_F)
			for frame in 700:
				if v.cloth.finished():break
				await tree.physics_frame
			assert(v.cloth.finished())
		tap(KEY_E)
		return
	if v==g.yard.light:
		if second:
			tap(KEY_F)
			for i in 209:await tree.physics_frame
			tap(KEY_F)
		else:
			key(KEY_SPACE)
			key(KEY_RIGHT)
			for i in 73:await tree.physics_frame
			key(KEY_RIGHT,false)
			key(KEY_UP)
			for i in 14:await tree.physics_frame
			key(KEY_UP,false)
			key(KEY_SPACE,false)
			for i in 209:await tree.physics_frame
		assert(v.phase=="together")
		tap(KEY_E)
		return
	if v==g.yard.game:
		match v.mode:
			"man","paste":
				tap(KEY_F)
				if second:tap(KEY_RIGHT)
				tap(KEY_E)
			"toss":
				tap(KEY_SPACE)
				for i in 27:await tree.physics_frame
				tap(KEY_LEFT)
				for i in 95:await tree.physics_frame
				tap(KEY_F)
			"build":
				tap(KEY_F)
				tap(KEY_E)
			"serve":
				for i in 3:
					if second:
						tap(KEY_E)
						tap(KEY_E)
					else:tap(KEY_F)
					for j in 51:await tree.physics_frame
				tap(KEY_E)
		assert(not g.ui.game)
		return
	if v==g.ui.home.story.spoon:
		for i in 154:await tree.physics_frame
		for pause in [22,19,64,0]:
			tap(KEY_SPACE)
			for i in pause:await tree.physics_frame
		for i in 298:
			if not g.ui.game:break
			await tree.physics_frame
		assert(not g.ui.game and g.read.lane_beats.size()==4)
		return
	if v==g.eve.scissors:
		if second:tap(KEY_F)
		else:
			tap(KEY_UP)
			tap(KEY_RIGHT)
			tap(KEY_DOWN)
			tap(KEY_SPACE)
		tap(KEY_E)
		return
	if v==g.june.duster:
		tap(KEY_E)
		for frame in 267:
			if v.help.is_empty():break
			await tree.physics_frame
		assert(v.left==[3])
		tap(KEY_E)
		return
	if v==g.booth.keys:
		for k in [KEY_A,KEY_S,KEY_D,KEY_SPACE,KEY_G,KEY_T,KEY_H,KEY_K]:
			tap(k)
			await tree.physics_frame
		assert(v.ready)
		tap(KEY_E)
		return
	if v==g.north.games:
		if v.mode=="edit":
			for i in 274:
				if g.north.film.stage=="edit":break
				await tree.physics_frame
			assert(g.north.film.stage=="edit")
			if "--reverse-tape" in OS.get_cmdline_user_args():tap(KEY_F)
			else:tap(KEY_E)
		elif v.mode in ["replay","wait"]:
			for i in 211:
				if not g.ui.game:return
				await tree.physics_frame
		else:
			var game_id=v.mode
			if game_id=="beans":
				tap(KEY_SPACE)
				for i in 43:await tree.physics_frame
				tap(KEY_E)
			else:tap(KEY_E)
			for i in 950:
				if not g.ui.game:return
				if game_id=="beans" and i==360:tap(KEY_F)
				await tree.physics_frame
			fail("village activity "+game_id)
		return
	if v==g.pe.game:
		tap(KEY_E)
		for frame in 1570:
			if not g.ui.game:return
			await tree.physics_frame
		fail("flight")
		return
	if v==g.sunny.mirror:
		for i in 13:await tree.physics_frame
		if v.mode=="light":
			tap(KEY_E)
			for i in 576:
				await tree.physics_frame
				if v.reveal==1.:break
			assert(v.spots==3 and v.reveal==1.)
			tap(KEY_E)
			assert(g.read.has("sunspot") and not g.ui.game)
			print("LIGHT_PASS")
		elif "--reverse-tape" in OS.get_cmdline_user_args():
			key(KEY_SPACE)
			for i in 292:
				if not g.ui.game:break
				await tree.physics_frame
			key(KEY_SPACE,false)
			assert(g.read.rubbed)
		else:
			tap(KEY_E)
			assert(not g.read.rubbed)
		return
	if v==g.dorm.water:
		var pick=2 if "--reverse-tape" in OS.get_cmdline_user_args() or (g.ui.home.active and second) else (1 if downstairs or g.ui.home.active else 0)
		for k in pick+1:tap(KEY_TAB)
		for frame in 67:await tree.physics_frame
		tap(KEY_SPACE)
		for frame in 27:await tree.physics_frame
		assert(v.caught==pick and v.mask & (1<<pick))
		tap(KEY_E)
		assert(g.read.jar_seen==v.TAG[pick])
		print("JAR_OK ",g.read.jar_seen)
		return
	if v==g.dorm.ferry:
		tap(KEY_1)
		for i in 240:
			if v.act==1:break
			await tree.physics_frame
		assert(v.act==1)
		key(KEY_F)
		for i in 481:
			if v.act==2:break
			await tree.physics_frame
		key(KEY_F,false)
		assert(v.act==2 and not v.uncovered)
		tap(KEY_2)
		for i in 498:
			if not g.ui.game:break
			await tree.physics_frame
		assert(g.read.ferry_port=="bridge" and g.read.ferry_hidden)
		print("RIVER_OK ",g.read.ferry_port)
		return
	if v==g.night:
		for frame in 33:await tree.physics_frame
		if "--reverse-tape" in OS.get_cmdline_user_args():
			tap(KEY_E)
		else:
			tap(KEY_SPACE)
			assert(v.taps==1)
			for frame in 65:await tree.physics_frame
			assert(v.taps==0 and v.times==1)
			for frame in 14:await tree.physics_frame
			tap(KEY_SPACE)
			for frame in 22:await tree.physics_frame
			tap(KEY_SPACE)
		for frame in 147:
			await tree.physics_frame
			if not g.ui.game:break
		assert(g.ui.game==null and g.read.has("returned_signal"))
		return
	if v==g.morning:
		assert(v.item==0 and v.mode=="answer")
		tap(KEY_SPACE)
		assert(v.mode=="look" and v.hidden.is_visible_in_tree())
		tap(KEY_SPACE)
		tap(KEY_3)
		assert(v.mode=="wrong" and v.marks==1)
		for i in 64:await tree.physics_frame
		tap(KEY_E if second else KEY_2)
		for i in 52:await tree.physics_frame
		assert(v.item==1 and v.mode=="answer")
		tap(KEY_SPACE)
		assert(v.mode=="look" and g.eye.fov<16.)
		tap(KEY_SPACE)
		tap(KEY_E if second else KEY_1)
		for i in 55:await tree.physics_frame
		assert(v.item==2)
		tap(KEY_1)
		for i in 62:await tree.physics_frame
		assert(g.read.copies==1)
		tap(KEY_H)
		assert(v.notice.contains("压线"))
		if second:key(KEY_A)
		else:
			var mouse=InputEventMouseButton.new()
			mouse.pressed=true
			mouse.position=v.origin(g.ui)+v.SEAL
			mouse.button_index=MOUSE_BUTTON_LEFT
			g._input(mouse)
			assert(v.pulling)
			mouse.pressed=false
			mouse.position=v.origin(g.ui)+v.PENCIL
			g._input(mouse)
			assert(v.mode=="right")
		for i in 211:
			if not g.ui.game:break
			await tree.physics_frame
		if second:key(KEY_A,false)
		assert(g.read.zero and not g.ui.game)
		print("QUIZ_OK")
	elif v.mode=="knock":
		tap(KEY_SPACE)
		assert(v.knocks==1 and v.mode=="knock")
		tap(KEY_E)
		for i in 29:await tree.physics_frame
		assert(not g.ui.game)
		print("ANSWER_OK")
	else:
		assert(v.mode=="aim")
		tap(KEY_SPACE)
		for i in 20:await tree.physics_frame
		assert(v.mode=="rest" and not v.success)
		if second:tap(KEY_E)
		else:
			key(KEY_SPACE)
			for i in 49:await tree.physics_frame
			key(KEY_SPACE,false)
		for i in 154:
			if not g.ui.game:break
			await tree.physics_frame
		if g.ui.game:fail("wrong cap landing")
		assert(g.read.has("landed")!=second)
		print("CAP_OK ",v.tries)
func autumn():
	assert(g.phase=="soda" and not g.room.visible and g.park.ground.visible)
	await walk(314.106,4.447)
	await interact("soda")
	await walk(312.617,1.036)
	await walk(310.235,.843)
	await walk(309.72,-.446)
	await interact("caps")
	assert(g.phase=="terminal" and g.lab.running)
	await walk(3000.,2.237)
	await walk(3002.271,2.247)
	await interact("terminal")
	var code=g.lab.Way
	var extra="--reverse-tape" in OS.get_cmdline_user_args()
	assert(g.phase=="send_17" and code.valid(g.read) and g.lab.room.form)
	var result=code.result(g.read)
	assert(result==(("home" if extra else "bell") if second else ("lend" if extra else "clock")))
	await walk(3000.,2.231)
	await walk(3000.,-3.67)
	await interact("send_17")
	assert(not g.lab.running and not g.lab.room.node.visible)
	assert(code.screen(g.read)==(("windows" if extra else "pair") if second else "private"))
	print("COMPUTER_ROUTE_PASS ",result," ",code.screen(g.read))
	assert(g.read.cap and g.phase=="proof" and g.room.visible and not g.park.ground.visible)
	notes(false)
	await interact("proof")
	await breakfast()
	assert(g.phase=="rank" and not g.morning.pile.visible and g.term.grade.visible)
func breakfast():
	var path=2*int("--reverse-tape" in OS.get_cmdline_user_args())+int(second)
	assert(g.phase=="breakfast" and g.meal.running)
	await walk(680.,-1.289)
	if path<3:
		var x=680.+(path-1)*5.68
		await walk(x,-1.289)
		await walk(x,-4.053)
		await interact(g.meal.COUNTER[path])
		assert(g.meal.carrying and g.meal.chosen==path and g.meal.tray.is_visible_in_tree())
		assert(g.saves.read_page("breakfast").read.dish==path)
		if not path:
			tap(KEY_X)
			assert(g.west.active and not g.meal.tray.is_visible_in_tree())
			tap(KEY_X)
			assert(g.meal.tray.is_visible_in_tree() and g.meal.running and not g.west.active)
		tap(KEY_ESCAPE)
		assert(tree.paused)
		tap(KEY_ESCAPE)
		if path==1:key(KEY_SHIFT)
		await walk(x,-1.289)
		if path!=0:
			await walk(680.,-1.289)
			await walk(680.,g.meal.SEATS[path].z-1.288)
		var p=g.meal.SEATS[path]
		await walk(p.x+680.,p.z-1.288)
		if path==1:key(KEY_SHIFT,false)
		await interact(g.meal.PLACES[path])
		assert(g.read.meal_place==path and not g.meal.carrying)
		print("TRAY_PASS ",path," spill=",g.read.meal_spill)
		await walk(680.,p.z-1.288)
		await walk(680.,-1.289)
	else:
		await walk(678.417,-1.287)
		await walk(680.,-1.289)
	var n=lamp_outcome()
	if n>=0:
		await walk(684.115,-1.28)
		await interact("calico")
		assert(g.saves.read_page("breakfast").read.paw_mark==n)
		assert("calico" not in g.offered())
	else:assert("calico" in g.offered() and not g.read.has("paw_mark"))
	await walk(688.42,-1.254)
	await interact("breakfast")
	assert(g.phase=="rank" and not g.meal.running and not g.meal.root.visible)
	assert(g.read.has("dish")==(path!=3))
	print("BREAKFAST_ROUTE_OK ",path)

func childhood():
	assert(g.phase=="player" and not g.room.visible)
	await walk(309.699,-.498)
	await interact("player")
	assert(g.phase=="satchel")
	assert(not g.park.allowed(g) and g.park.band==0)
	tap(KEY_F)
	assert(g.park.band==1 and g.park.part.JuniorSatchel.visible)
	await walk(310.812,-7.105)
	await walk(307.178,-7.114)
	tap(KEY_F)
	assert(not g.park.allowed(g))
	tap(KEY_F)
	await interact("satchel")
	assert(g.phase=="answer" and not g.park.allowed(g))
	tap(KEY_F)
	assert(not g.park.allowed(g))
	tap(KEY_F)
	await walk(306.562,-7.394)
	assert(not g.park.allowed(g))
	tap(KEY_F)
	assert(g.park.allowed(g))
	await interact("answer")
	assert(g.phase=="roll" and g.read.called and g.room.visible and g.room.yard.visible and not g.park.ground.visible)
	print("TAPE_DATES_OK")

func interact(id):
	var diff=g.spots[id][0]-g.eye.global_position
	g.player.rotation.y=atan2(-diff.x,-diff.z)
	g.eye.rotation.x=atan2(diff.y,Vector2(diff.x,diff.z).length())
	for i in 3: await tree.physics_frame
	if g.active!=id:
		fail([id,g.active])
		return
	record_words()
	if proof:next_id=id
	print("INTERACT ",id," at ",g.player.position)
	tap(KEY_E)
	for count in 60:
		await tree.physics_frame
		while g.locked: await tree.physics_frame
		if g.ui.game:
			await small_game()
			continue
		if g.report.dialing:
			tap(KEY_3)
			tap(KEY_7)
			tap(KEY_0)
			assert(g.report.dialing and g.ui.dial_again)
			tap(KEY_ESCAPE)
			assert(tree.paused)
			tap(KEY_E)
			assert(g.report.dialing)
			tap(KEY_ESCAPE)
			if second:
				tap(KEY_E)
			else:
				tap(KEY_0)
				var press=InputEventMouseButton.new()
				press.pressed=true
				press.button_index=MOUSE_BUTTON_LEFT
				press.position=g.eye.unproject_position(g.report.keypad[2].global_position)
				g._input(press)
				assert(g.report.number=="03")
				tap(KEY_7)
			while g.locked: await tree.physics_frame
			assert(not g.report.dialing)
			print("PHONE_PASS")
			continue
		if id=="book" and count==1:
			assert(g.notebook.current==1 and g.notebook.sheets[1].is_visible_in_tree())
			tap(KEY_A)
			while g.locked: await tree.physics_frame
			assert(g.notebook.current==0 and not g.notebook.sheets[1].visible)
			tap(KEY_D)
			while g.locked: await tree.physics_frame
			assert(g.notebook.current==1 and not g.notebook.sheets[0].visible)
			print("BOOK_PASS")
		if id=="tin" and count==0:
			assert(g.ui.offering and g.room.tin.visible and g.room.tin.position.z < .1)
			tap(KEY_ESCAPE)
			assert(tree.paused)
			tap(KEY_E)
			assert(g.ui.offering and g.room.tin.visible)
			tap(KEY_ESCAPE)
		if id=="tin" and count==1:
			assert(not g.ui.offering and not g.room.tin.visible and g.girl.hold_item=="")
		if g.snow.tying:
			await knots()
			continue
		if g.graduation.aiming:
			assert(id=="camera" and g.ui.finder)
			var before=g.eye.fov
			tap(KEY_UP)
			assert(g.eye.fov<before)
			tap(KEY_ESCAPE)
			tap(KEY_E)
			assert(tree.paused and g.ui.finder)
			tap(KEY_ESCAPE)
			key(KEY_A)
			for i in 13: await tree.physics_frame
			key(KEY_A,false)
			tap(KEY_E)
			assert(not g.graduation.aiming)
			continue
		if g.touch.mode!="":
			await perform(g.touch.mode)
			continue
		if g.saturday.sketch.drawing:
			draw_test()
			continue
		if g.mist.open:
			var button=InputEventMouseButton.new()
			button.button_index=MOUSE_BUTTON_LEFT
			button.button_mask=MOUSE_BUTTON_MASK_LEFT
			button.pressed=true
			button.position=g.get_viewport().get_visible_rect().size*.5
			if g.mist.late_visit:
				assert(first_marks==hash(g.mist.marks.get_data()))
				if id=="lastglass":
					var sill=g.mist.sill
					assert(sill.open and sill.rows.size()==2)
					assert((sill.rows[1][0].id=="hoop")==(downstairs and not second))
					# One reader walks past. Everyone else opens each memory,
					# then taps the pair they have actually left on the pane.
					if "--reverse-tape" not in OS.get_cmdline_user_args() or not second:
						for side in 2:
							for j in sill.rows[side].size():
								tap(KEY_LEFT if side==0 else KEY_RIGHT)
							assert(sill.chosen(side)==sill.rows[side][-1])
						tap(KEY_F)
						assert(g.read.has("sill_pair"))
					assert(hash(g.mist.marks.get_data())==first_marks)
			else:
				var original=hash(g.mist.marks.get_data())
				g._input(button)
				assert(g.mist.strokes>0)
				first_marks=hash(g.mist.marks.get_data())
				assert(first_marks!=original)
			tap(KEY_E)
			continue
		if g.ui.home.tail or g.ui.final or g.ui.caption=="": return
		if g.ui.exchange:
			if not second:tap(KEY_R)
			if downstairs:tap(KEY_R)
			tap(KEY_E)
			continue
		if g.ui.options.size()>0:
			assert(g.ui.options.size()==2)
			if proof:picked[g.ui.history.size()]=g.ui.options.duplicate()
			if id=="longstreet":tap(KEY_2 if second and not town_waited else KEY_1);town_waited=true
			elif id=="door":tap(KEY_1 if downstairs else KEY_2)
			elif id=="duty":tap(KEY_2 if lamp_outcome()<0 else KEY_1)
			elif choices==1:
				var mouse=InputEventMouseButton.new()
				mouse.pressed=true
				mouse.button_index=MOUSE_BUTTON_LEFT
				mouse.position=g.ui.choice_rect(1 if second else 0).get_center()
				g._input(mouse)
			elif id=="lastglass" and "--reverse-tape" in OS.get_cmdline_user_args():tap(KEY_1)
			else: tap(KEY_2 if second else KEY_1)
			choices+=1
		else: tap(KEY_E)
	fail("dialogue too long")

func pass_the_note():
	var diff=g.term.seats[2].origin-g.eye.global_position
	g.player.rotation.y=atan2(-diff.x,-diff.z)
	g.eye.rotation.x=atan2(diff.y,Vector2(diff.x,diff.z).length())
	for j in 6:await tree.physics_frame
	assert(g.active==g.results.TAG and g.results.focus==2)
	tap(KEY_F)
	for j in 148:await tree.physics_frame
	assert(g.ui.game==g.results and g.results.mode=="letter")
	if second:
		tap(KEY_F)
		for j in 40:await tree.physics_frame
	tap(KEY_E)
	for j in 58:await tree.physics_frame
	for j in 16:
		if g.ui.caption=="":break
		tap(KEY_E)
	assert(g.read.covered==2 and g.read.opened==(2 if second else 0))
	assert(g.saves.read_page("rank").read.opened==g.read.opened)
	print("NOTE_PASS ",g.read.covered," opened=",g.read.opened)

func morning_go():
	var day=g.station
	assert(day.running and day.early!=second)
	if not second:
		await walk(3601.318,4.391)
		var seat=g.spots.coach_seat[0]-g.eye.global_position
		g.player.rotation.y=atan2(-seat.x,-seat.z)
		g.eye.rotation.x=atan2(seat.y,Vector2(seat.x,seat.z).length())
		for n in 3:await tree.physics_frame
		assert(g.active=="coach_seat")
		tap(KEY_R)
		for n in 6:
			if g.ui.caption=="":break
			tap(KEY_E)
		assert(g.read.pouch_sit)
		await interact("coach_seat")
		await walk(3603.162,3.784)
		await walk(3604.323,3.441)
		await interact("teastall")
		await walk(3602.418,2.543)
		await walk(3600.681,1.457)
		await interact("pack_bag")
		assert(day.bag.finished()==4 and "coach_case" in g.read)
		await walk(3602.957,1.407)
		await walk(3603.026,-1.741)
		await interact("sendoff")
	else:
		await walk(3597.224,3.219)
		await walk(3593.505,2.79)
		await interact("coach_notice")
		await walk(3594.986,2.757)
		await interact("weigh")
		assert(g.read.coach_letter[0]==3)
		await walk(3597.183,3.015)
		await interact("mailbox")
	assert(g.phase=="lastdesk" and not g.station.running and day.valid(g.read))
	print("COACH_ROUTE_PASS ",g.read.rain_reply)

func wait_downstairs():
	var land=g.porter.land
	assert(land.now and g.phase=="gatehouse" and not g.room.visible and g.girl.visible)
	var p=g.porter.P.x
	await walk(p+2.395,.192)
	await interact("porter_log")
	assert(land.entries[1].text=="吴秋兰")
	await interact("porter_cubby")
	await walk(p+2.473,-.614)
	await interact("porter_gift")
	await interact("porter_stove")
	await walk(p+.121,-1.396)
	await interact("porter_steps")
	await walk(p-1.672,-1.228)
	await interact("porter_pegs")
	await interact("porter_boot")
	await walk(p-2.94,-1.492)
	await interact("porter_pump")
	await interact("porter_girl")
	await walk(p-.991,-1.128)
	await walk(p-.968,1.493)
	await walk(p-2.347,1.527)
	await interact("porter_yarn")
	await interact("porter_card")
	await interact("porter_clock")
	await interact("porter_satchel")
	await walk(p+.452,1.419)
	await interact("porter_box")
	await walk(p+2.461,1.019)
	await interact("porter_phone")
	await walk(p+1.437,1.583)
	await interact("gatehouse")
	assert(not land.now and g.phase=="return" and g.room.visible)
	assert(g.wish==(2 if second else 1) and g.heard!=second)
	assert(g.read.porter_spare==("bag" if second else "nail"))
	assert(g.read.porter_thread==("pencil" if second else "sleeve"))
	assert(not g.read.has("rewind") and not g.read.has("roll"))
	print("WAIT_ROUTE_PASS ",g.read.porter_asked)

func wait_upstairs(go_back,seat):
	await walk(5.15,.25)
	await interact("window")
	await walk(5.2,9.26)
	await interact("four")
	await walk(5.2,17.15)
	await interact("five")
	await walk(5.37,19.5)
	if not second:
		tap(KEY_F)
		assert(g.ui.game==g.room.landing)
		for i in 3:
			tap(KEY_E)
			for j in 81:await tree.physics_frame
			assert(g.room.landing.stage==i+1)
		tap(KEY_E)
		assert(not g.ui.game and g.read.has("doorstep"))
		for j in 7:
			if g.ui.caption=="":break
			tap(KEY_E)
		assert(g.phase=="home" and not g.focusing)
		print("PEEPHOLE_OK")
	await interact("home")
	await childhood()
	await walk(60,-1.56)
	await interact("roll")
	assert(g.ui.tape_choice and g.room.tape_light.visible)
	assert(g.room.called and not g.room.stub.visible)
	tap(KEY_H)
	assert(g.ui.hint.contains("录音机") and g.ui.hint_time>0.)
	if seat!="":await move_seat(seat)
	if go_back:
		await walk(60,3.23)
		await interact("rewind")
		assert(not g.ui.tape_choice and not g.room.tape_light.visible)
	assert(g.heard==go_back)
	await walk(60,-8.93)
	await interact("receipt")
	assert(g.wish==(2 if second else 1))
	assert(not g.visitor.active and not g.visitor.frame.visible and g.read.get("seat_for","")==seat)

func share_supper():
	assert(g.phase=="moonoven" and g.batch.land.running and not g.dorm.running)
	var b=g.batch.P.x
	var short="--reverse-tape" in OS.get_cmdline_user_args()
	if not short:
		await walk(b-3.356,2.232)
		await interact("batch_phone")
		await walk(b-1.944,1.947)
		await interact("batch_towel")
		await interact("batch_ledger")
		await walk(b+.132,2.062)
		await interact("batch_hook")

		await walk(b+.03,-1.703)
		await walk(b-.612,-2.244)
		await interact("batch_dough")
		await interact("batch_seeds")
		await walk(b-.69,-3.243)
		await interact("batch_stamps")
		await interact("batch_turn")
		await walk(b+.751,-3.907)
		await interact("batch_pump")
		await walk(b+1.66,-3.969)
		await interact("batch_team")
		await interact("batch_tins")
		await walk(b+2.873,-3.575)
		await interact("batch_flour")
		await walk(b+1.588,-3.601)
		await walk(b+1.583,-1.528)
		await walk(b+2.773,-1.539)
		await interact("batch_ticket")
		await walk(b+3.519,-1.539)
		await interact("batch_weight")
		await interact("batch_wrapping")
		await walk(b+1.551,-1.54)
		await walk(b+.017,-1.576)
		await walk(b+.02,1.941)
		await walk(b+2.574,2.213)
		await interact("batch_two")
		await interact("batch_crumb")
	await walk(b+3.377,3.178)
	await interact("moonoven")
	assert(g.read.batch_for==("them" if second else "me"))
	if g.ui.home.active:
		assert(g.phase=="moonoven" and g.ui.home.tail and g.ui.home.invitation()=="halfstorey")
		return
	assert(g.phase=="halfstorey" and not g.batch.land.running)
	assert(g.read.has("batch_gold")!=short and g.read.has("batch_piece")!=short and g.read.has("batch_knot")!=short)
	assert(g.ui.history.any(func(row):return row[1].contains("这回可得等我" if second else "远然——收！")))
	print("BATCH_ROUTE_PASS ",g.read.batch_for," direct ",short)

func home_for_new_year():
	assert(not g.dorm.running and g.loft.land.running and g.phase=="halfstorey")
	var b=g.loft.P.x
	if not second:
		await walk(b+4.02,-.471,5.96)
		await interact("loft_pear")
		await interact("loft_tower")
		if g.read.get("pipe_kept")=="cuff":
			await walk(b+4.051,2.854,5.96)
			await walk(b+6.485,2.893,5.96)
			await walk(b+6.278,.238,5.96)
			await interact("loft_two")
			await walk(b+6.175,2.787,5.96)
			await walk(b+4.051,2.854,5.96)
		await walk(b+3.272,2.769,5.96)
		await interact("loft_bed")
	await walk(b+4.051,3.18,5.96)
	await walk(b+.66,3.17,5.96)
	await walk(b-.939,2.454,5.96)
	if not second:await interact("loft_spoon")
	await walk(b-1.05,-2.499,4.47)
	await interact("loft_book")
	if not second or g.read.get("pipe_kept")=="kite":await interact("loft_strip")
	if g.read.has("pipe_kept"):assert(g.read.get("pipe_later")==("loft_strip" if second else "loft_two"))
	await walk(b+1.04,-2.482,4.47)
	if not second:await interact("loft_sill")
	await walk(b+1.04,2.537,2.98)
	await walk(b-1.03,2.453,2.98)
	if not second:await interact("loft_hook")
	await walk(b-1.05,-2.54,1.49)
	if not second:await interact("loft_roof")
	await walk(b+1.041,-2.642,1.49)
	if not second:await interact("loft_bun")
	await walk(b+1.04,2.529,.0)
	await walk(b-.433,3.257,.0)
	if not second:await interact("loft_mail")
	await walk(b,3.396,.0)
	await walk(b,9.852,.0)
	if not second:
		await walk(b-1.951,10.08,.0)
		await interact("loft_yard_bake")
	await walk(b+1.39,9.412,.0)
	await interact("halfstorey")
	assert(g.read.loft_exit==("pair" if second else "alone"))
	assert(g.read.loft_page==([1,0,1] if second else [0,1,0]))
	assert(g.read.get("loft_rhythm",[]).size()==(0 if second else 36))
	if g.ui.home.active:
		assert(g.phase=="halfstorey" and g.ui.home.tail and g.ui.home.invitation()=="")
	else:assert(not g.loft.land.running and g.pe.running and g.phase=="stand")
	print("LOFT_ROUTE_PASS ",g.read.loft_exit)

func run(game):
	g=game
	tree=g.get_tree()
	proof="--read-through" in OS.get_cmdline_user_args()
	if proof:tree.physics_frame.connect(record_words)
	second="--second" in OS.get_cmdline_user_args()
	await tree.process_frame
	tap(KEY_E)
	tap(KEY_ESCAPE)
	assert(g.ui.paused)
	tap(KEY_ESCAPE)
	assert(not g.ui.paused)
	tap(KEY_F6)
	tap(KEY_F7)
	assert(not g.ui.film and not g.ui.bob)
	tap(KEY_F6)
	tap(KEY_F7)
	tap(KEY_H)
	assert(g.phase=="stop")
	await walk(101.472,3.778)
	await interact("stop")
	assert(g.phase=="alight")
	await interact("alight")
	assert(g.phase=="bus" and is_zero_approx(g.player.position.y))
	await walk(97.53,.37)
	await interact("bus")
	await walk(104.2,.37)
	await walk(104.2,-3.48)
	await interact("notice")
	await walk(-1.22,-.42)
	await interact("newmate")
	assert(g.phase=="looseleaf" and g.term.autumn.leaf.is_visible_in_tree())
	await interact("looseleaf")
	assert(g.phase=="blink" and g.sunny.running and g.sunny.scene.root.visible)
	if not second:
		await interact("ray")
		assert(g.phase=="blink" and g.read.has("sunspot"))
	await walk(-1.196,-3.141)
	await interact("blink")
	assert(g.phase=="duty" and g.read.has("empty_list")==second)
	assert(not g.sunny.running and not g.sunny.scene.root.visible)
	assert(not g.term.autumn.leaf.visible and g.term.autumn.essay.is_visible_in_tree())
	await walk(1.23,3.91)
	if not second:
		await interact("relay")
		assert(g.phase=="duty" and g.read.has("relay"))
		var back=g.player.transform
		var dir=g.spots.westdoor[0]-g.eye.global_position
		g.player.rotation.y=atan2(-dir.x,-dir.z)
		g.eye.rotation.x=atan2(dir.y,Vector2(dir.x,dir.z).length())
		for frame in 3:await tree.physics_frame
		assert(g.active=="westdoor")
		tap(KEY_E)
		assert(g.west.active)
		tap(KEY_X)
		assert(not g.west.active and back.origin.distance_to(g.player.position)<.03 and g.phase=="duty")
		print("PAPER_DOOR_PASS")
	await interact("duty")
	assert(g.read.fish_by==posmod(lamp_outcome(),4))
	assert(g.magazine.game.rules.valid(g.read))
	await walk(1.22,-3.176)
	await interact("erase")
	assert(not g.spring.mark.visible)
	await autumn()
	await walk(-1.22,-3.28)
	await interact("rank")
	assert(g.term.desks.visible and g.phase=="findname")
	if "--reverse-tape" in OS.get_cmdline_user_args():await pass_the_note()
	await walk(-1.22,-.42)
	await interact("findname")
	await walk(260,.253)
	await walk(258.734,-.415)
	await interact("slip")
	await walk(262.142,-.436)
	await interact("extension")
	assert(g.read.has("asked_lunch")==second and not g.report.office.visible)
	await walk(99.49,-.17)
	await interact("ride")
	await cycling(false)
	await walk(217.15,-23.917)
	await interact("palace")
	await walk(220,-25.144)
	await walk(220,-27.736)
	await walk(224.837,-29.367)
	await interact("paper")
	await walk(220.023,-29.371)
	await walk(220.023,-31.276)
	await interact("study")
	await walk(219.958,-27.481)
	await walk(219.965,-24.431)
	await walk(222.928,-23.791)
	await interact("racks")
	await cycling(true)
	if not second:
		assert(g.booth.running and not g.saturday.campus.visible)
		await walk(1899.,.975)
		await walk(1898.334,-.213)
		await interact("dub_leaf")
		await walk(1899.931,-.278)
		await interact("dub")
		assert(g.phase=="dub_gate" and g.read.duet==[0,2,4,-1,7,6,9,12])
		await walk(1900.272,2.304)
		await interact("dub_gate")
		assert(not g.booth.running and g.phase=="snack")
		print("SIDE_B_PASS ",g.read.duet)
	assert(g.ui.history.any(func(row):return row[1].contains("在楼上也听得到"))==(not second))
	await walk(103,.18)
	await interact("snack")
	assert(g.read.has("fish")==second)
	await walk(1.2,-.42)
	await walk(-1.22,-.42)
	await interact("girl")
	tap(KEY_TAB)
	assert(g.ui.log_open and g.ui.history.size()>0 and tree.paused)
	var rewind=g.ui.replay
	tap(KEY_HOME)
	assert(rewind.target==0 and rewind.first==0)
	tap(KEY_SPACE)
	for j in 161:await tree.physics_frame
	assert(rewind.play and rewind.target==1)
	tap(KEY_SPACE)
	tap(KEY_F)
	assert(rewind.group==1 and not rewind.play)
	tap(KEY_E)
	assert(g.read.underline[0].contains("小满") and g.read.underline==rewind.picked)
	var page=g.saves.read_page(g.saves.last_page)
	assert(page.read.underline==rewind.picked)
	if second:
		tap(KEY_E)
		assert(not g.read.has("underline") and not g.saves.read_page(g.saves.last_page).read.has("underline"))
	else:
		tap(KEY_UP)
		tap(KEY_E)
		assert(g.read.underline!=page.read.underline)
	print("TAPE_RECALL_PASS ",not second)
	tap(KEY_TAB)
	assert(not tree.paused)
	await interact("book")
	assert(g.girl.hold_item=="")
	await interact("drawer")
	await walk(-1.22,.97)
	await walk(-3.18,.97)
	await interact("orange")
	await walk(-1.22,.97)
	await walk(-1.22,-3.73)
	if lamp_outcome()>=0:
		await walk(-1.22,-3.19)
		await walk(.587,-3.186)
		await interact("lantern")
		assert(g.phase=="podium" and "lantern" not in g.offered())
	await interact("podium")
	assert("lantern" not in g.offered())
	await walk(1.19,-3.15)
	await walk(1.22,-3.98)
	await walk(3.21,-4.)
	await interact("door")
	var go_back=(not second) != ("--reverse-tape" in OS.get_cmdline_user_args())
	var seat=("row" if second else "door") if "--reverse-tape" in OS.get_cmdline_user_args() else ""
	if downstairs:await wait_downstairs()
	else:await wait_upstairs(go_back,seat)
	assert(g.dad.visible and g.dad.is_visible_in_tree())
	await walk(5.41,-3.6)
	await interact("return")
	await walk(1.25,-3.67)
	await walk(1.25,-.42)
	await walk(-1.23,-.42)
	await interact("tin")
	await walk(-1.23,.97)
	await walk(-3.18,.97)
	await interact("peel")
	await walk(-1.22,.97)
	await walk(-1.22,-.42)
	await walk(1.22,-.42)
	await walk(1.22,-3.77)
	await walk(3.26,-4.)
	await interact("exit")
	await snow_walk()
	assert(g.phase=="monday" and not g.ui.final and g.room.stub.is_visible_in_tree())
	assert(g.room.stub.global_position.is_equal_approx(g.spots["monday"][0]))
	assert(not g.dad.visible and g.girl.visible and g.girl.position==g.spring.rows.SEAT and not g.room.flakes.visible)
	await walk(-1.23,-.42)
	await interact("monday")
	if downstairs:
		assert(g.ui.history.any(func(row):return ("笔管里瞧" if second else "右边的手套") in row[1]))
	await snow_visit("--reverse-tape" in OS.get_cmdline_user_args())
	await walk(2299.516,1.079)
	await interact("snowcut")
	assert(g.read.eve_petals==(8 if second else 2) and g.eve.ringing)
	await walk(2300.764,1.1)
	await walk(2300.764,-.971)
	await interact("nightline")
	assert(g.read.eve_message==("call" if second else "note") and g.eve.lit)
	await walk(2302.18,-1.1)
	await interact("firelight")
	await eat_in_yard("--reverse-tape" in OS.get_cmdline_user_args())
	print("SNOW_ROUTE_OK ",g.read.eve_message)
	assert(g.spring.exhibit.is_visible_in_tree())
	assert(g.spring.paper.albedo_texture.get_image().save_png_to_buffer()==g.read.charcoal)
	await walk(1.213,3.941)
	await interact("exhibit")
	await walk(1.224,-3.08)
	await interact("stapler")
	await market_day()
	assert(g.read.has("north_shift")==second and g.read.has("north_fare"))
	assert(("29 日" if second else "26 日") in g.ui.date_card)
	await summer()
	await fair_day("--reverse-tape" in OS.get_cmdline_user_args())
	await town_walk("--reverse-tape" in OS.get_cmdline_user_args())
	await autumn_field("--reverse-tape" in OS.get_cmdline_user_args())
	assert(g.read.has("north_remind")!=second)
	print("SAME_BRIDGE_PASS ",29 if second else 26)
	assert(g.read.has("byline")==(not second))
	assert(g.ui.history.any(func(row):return row[1].contains("全压成饼" if second else "签字得签我的")))
	assert(g.dorm.running and g.phase=="dorm")
	if not second:
		await walk(712.516,-.087)
		await interact("bottle")
		await walk(712.802,.073)
		await interact("jar_light")
		await walk(711.63,.634)
		await interact("bedfoot")
		await walk(712.07,-.849)
		await interact("theatre")
		assert(g.read.has("bedfoot") and g.saves.read_page("dorm").read.ferry_port=="bridge")
		assert("dorm_ticket" in g.offered() and g.dorm.boat.is_visible_in_tree() and not g.dorm.stub.visible)
		if downstairs:
			take_for_window()
			await interact("dorm_ticket")
			assert(g.saves.read_page("dorm").read.dorm_ticket and not g.focusing and g.dorm.stub.visible)
			assert("dorm_ticket" not in g.offered() and not g.read.has("wetwindow"))
	await walk(712.05,2.481)
	if not second:
		var overnight=g.saves.read_page("dorm")
		assert(overnight.read.has("wetwindow") and overnight.read.has("dorm_ticket")==downstairs)
		assert(overnight.history[-1][1]==g.ui.pedal_text and overnight.history[-1][0]=="田昊")
	await interact("dorm")
	await share_supper()
	await home_for_new_year()
	if not second:
		await walk(1250.,1.636)
		await interact("folding")
		assert(g.phase=="stand" and g.read.alongside and g.saves.read_page("stand").read.flight=="north")
		print("GLIDE_PASS ",g.read.flight)
	await walk(1248.533,3.555)
	await interact("stand")
	assert(not g.dorm.running and g.night.running and g.phase=="bags")
	await walk(580.,-9.094)
	await interact("bags")
	assert(g.night.running and not g.night.nodes.MyBundle.visible)
	await walk(579.34,9.213)
	await interact("swipe")
	assert(g.night.dark and g.phase=="walkout" and g.player.position.z<0.)
	await walk(580.257,.44)
	if not second:
		await interact("tapglass")
		assert(g.read.has("returned_signal"))
		assert(g.phase=="walkout")
	else:
		await interact("bib")
		assert(g.night.dark and not g.read.has("returned_signal"))
	await walk(579.31,9.211)
	await interact("walkout")
	assert(g.phase=="camera" and not g.night.running)
	assert(g.read.has("unanswered")==second)
	print("NIGHT_ROUTE_OK ",not second)
	await walk(103.47,3.43)
	await interact("camera")
	await walk(102.09,3.39)
	await walk(102.09,.71)
	var photo_at=g.ui.history.size()
	var frame=g.read.get("class_print",null)
	await interact("goodbye")
	assert(g.phase=="goodbye" and g.active=="goodbye" and g.read.photo_timer)
	assert(g.ui.history.size()==photo_at+3 and g.read.get("class_print",null)==frame)
	assert(g.saves.read_page("goodbye").read.photo_timer)
	assert(g.ui.looking_at_face() and not g.ui.action.is_empty())
	assert(g.player.position.distance_to(g.graduation.SIDE)<.03 and not g.focusing)
	if downstairs and not second:take_for_window()
	if g.read.has("jar_seen") or (downstairs and not second):
		await walk(101.435,.63)
		for k in ["gate_boat","gate_jar","gate_passes"]:
			if k not in g.offered():continue
			await walk(g.spots[k][0].x,.061)
			var before=g.player.position
			await interact(k)
			assert(g.phase=="goodbye" and k not in g.offered() and g.read.has(k))
			assert(not g.ui.looking_at_face())
			assert(g.graduation.kept_view.is_empty() and not g.focusing and g.player.position.distance_to(before)<.06)
		assert(g.read.has("gate_jar")==g.read.has("jar_seen"))
		assert(g.read.has("gate_boat")==g.read.has("ferry_port"))
		assert(g.graduation.stub.is_visible_in_tree()==downstairs)
		assert(g.ui.history.any(func(line):return line[1].contains("操场上有两个你"))==downstairs)
		print("WINDOW_TICKET_PASS ",downstairs)
		await walk(103.31,.54)
		await walk(102.09,.71)
	var talking=g.ui.history.size()
	await interact("goodbye")
	assert(g.ui.history.size()-talking<=22)
	var voices=g.ui.history.slice(photo_at).map(func(row):return row[1])
	if g.read.has("photo_spoken"):
		var again=voices.find("……这声咔嚓，是相机自己响的？")
		assert(again==0 and voices.slice(1,3)==["嗯。","那给我洗两张。"])
		print("TWO_COPIES_PASS 3 negatives, the same words twice")
	else:assert(not voices.has("那给我洗两张。"))
	for line in ["上次你说寝室的座儿满了。王杰说，其实一共就俩人。","那条鱼，你后来还演过吗？","去哪儿？"]:
		var answer_index=voices.find(line)
		if answer_index>=0:assert(voices[answer_index+1] in ["他光数了下铺，上铺还有俩。","就一场。下雨那天。","去省城。考完跟我妈去趟画室，把落下的东西搬回来。"])
	print("GATE_PORTRAIT_PASS ",talking-photo_at," ",g.ui.history.size()-talking)
	assert(g.june.running and g.phase=="blackrag")
	await walk(2100.676,-3.331)
	await walk(2100.08,-3.531)
	assert(g.june.china.node.visible and g.june.china.sticks.visible)
	await interact("blackrag")
	assert(g.ui.history.any(func(r):return r[1].contains("白粉笔拣出来")))
	assert(g.read.slate_keep==3)
	if not second or g.read.has("creek_touch"):
		await walk(2097.99,-3.542)
		await walk(2097.99,.422)
		if g.read.has("creek_touch"):
			await interact("june_cards")
			assert(g.ui.history.any(func(row):return ("空手洗衣服" if second else "放学鱼") in row[1]))
		if not second:
			await interact("june_window")
			assert(not g.june.family)
		await walk(2097.99,-3.542)
	if "--reverse-tape" in OS.get_cmdline_user_args():
		await walk(2101.854,-3.579)
		await interact("rain_join")
		assert(g.phase=="eaves" and g.drizzle.running)
		assert(g.ui.history.any(func(h):return h[1].contains("抢着数三" if second else "她拿伞尖")))
		print("CLINIC_RAIN_PASS ",g.read.town_steps)
		await walk(3299.149,2.051)
		await interact("rain_sign")
		await walk(3300.181,2.227)
		await interact("eaves")
		assert(g.read.rain_reply==("mail" if second else "meet"))
		assert(g.read.rain_beats==(g.drizzle.Yard.WALK.CALL if second else []))
		print("UMBRELLA_ROUTE_PASS ",g.read.rain_reply)
		await morning_go()
	else:
		await walk(2103.692,-3.733)
		await interact("raincheck")
		assert(not g.read.has("rain_reply"))
	assert(not g.june.running and g.phase=="lastdesk")
	print("RAIN_ROUTE_OK ",g.read.has("june_window"))
	var take_photo="--reverse-tape" not in OS.get_cmdline_user_args()
	if take_photo:
		tap(KEY_F)
		assert(g.ui.game==g.afterphoto)
		if second:tap(KEY_R)
		tap(KEY_E)
		while g.afterphoto.pushing:await tree.physics_frame
		tap(KEY_2 if second else KEY_1)
		assert(g.ui.game==null and g.read.recent_era==(2006 if second else 2000))
	await walk(147.54,-1.08)
	await interact("lastdesk")
	var stamp=lamp_outcome()
	if stamp>=0:
		await interact("thumbbook")
		assert(g.read.has("rail_story") and g.phase=="lastglass")
	if stamp>=0:
		await walk(149.31,-1.08)
		await walk(149.31,2.658)
		await interact("porchcat")
		assert(g.read.porchcat and g.ui.history.any(func(a):return a[1]==g.magazine.YEARS[stamp][0].get_slice("|",1)))
		await walk(149.31,-1.08)
	else:assert("porchcat" not in g.offered())
	print("CAT_ROUTE_OK ",g.read.fish_by," receipt=",stamp)
	notes(true)
	await walk(146.47,-1.08)
	await walk(146.47,1.79)
	if downstairs and not second:take_for_window()
	await interact("lastglass")
	await return_to_market()
	assert(g.ui.stack.pages.any(func(p):return p.key=="sill"))
	assert(g.ui.stack.pages.any(func(p):return p.key=="leaves")==(stamp>=0))
	if stamp>=0:assert(g.ui.history.any(func(a):return a[1]==g.folio.later(g.read)[0].get_slice("|",1)))
	var held="--reverse-tape" in OS.get_cmdline_user_args()
	assert(g.ui.history.any(func(row):return row[1].contains("你手心折的"))==held)
	assert(g.ui.history.any(func(row):return row[1].contains("面和得比我软。昨天"))==(held and not second))
	assert(g.ui.history.any(func(row):return row[1].contains("我把照片塞进邮册。" if second else "哪儿翻出来的老照片"))==take_photo)
	assert(g.ui.history.any(func(row):return row[1].contains("开一遍同学会"))!=take_photo)
	print("AFTERIMAGE_PASS ",g.read.get("recent_to","none"))
	assert(g.ui.replay.picked.is_empty()==second)
	assert(g.ui.history.any(func(l):return l[1].contains("我给你留了张底"))==(not second))
	assert(g.ui.history.any(func(line):return line[1].contains("想答，给人抢了"))==(seat=="row"))
	assert(g.ui.history.any(func(line):return line[1].contains("那道题我都听懂了"))==(seat=="door"))
	assert(g.ui.epilogue==(("正好" if not second else "上坡") if go_back else ("挂历纸" if not second else "后座")))
	assert(g.ui.history.any(func(row):return row[1].contains("李佳抱着书包")))
	assert(g.ui.history.any(func(row):return row[1].contains("第二张，我在修笔"))==go_back)
	assert(g.ui.history.any(func(row):return row[1].contains("放学后常与异性"))==(not second and not downstairs))
	assert(g.ui.history.any(func(row):return row[1].contains("进我屋，先敲" if second else "让我把话说完")))
	assert(g.ui.history.any(func(row):return row[1].contains("在小卖部门口练" if second else "我哥考了个第六")))
	var extra=int("--reverse-tape" in OS.get_cmdline_user_args())
	# Count real prompts, not repeated button presses in the games. The two
	# shorter readings deliberately miss the gate, the basin and the leaf call.
	# The long walk now includes whose hand to lend and who signs the album.
	var total=(23 if second else 24) if held else 39
	assert(g.read.has("photo_for")==(not held) and g.read.has("peach_name")==(not held))
	assert(g.read.has("jar_seen")==(not second))
	if downstairs:total+=3
	if held:
		assert(not g.read.has("bean_call") and not g.read.has("grove_share"))
	else:
		assert(g.read.bean_call==("name" if second else "mum"))
		assert(g.read.grove_share==("ours" if second else "sis"))
		assert(g.read.grove_game==("red" if second else "both"))
		assert(g.ui.history.any(func(h):return h[1].contains("红的蓝的你收好" if not second else "给门外那颗蓝的开门")))
	assert(g.ui.history.any(func(r):return r[1].contains("车库前头有人吆喝" if second else "从门口跑到二楼"))==(not extra or not second))
	if extra:
		assert(g.ui.history.any(func(r):return r[1].contains("我家还给你空着半间" if second else "刚买的馒头")))
		assert(g.ui.history.any(func(r):return r[1].contains("空相框"))==second)
		assert(g.ui.history.any(func(r):return r[1].contains("六个蛋"))==(not second))
		assert(g.ui.history.any(func(r):return r[1].contains("第四下"))==second)
	if not g.ui.final or g.truth==second or choices!=total or not g.ui.history.any(func(row):return row[1].contains("两条鱼旁边" if second else "有个很小的")):
		fail(["ending mismatch",g.ui.final,g.truth,choices,total])
		return
	assert(g.ui.history.any(func(row):return row[1].contains("卷子往门缝里塞"))==(not second and not downstairs))
	var ending_slots={"正好":"笔管","上坡":"坡底","挂历纸":"挂历","后座":"没骑出去"}
	assert(g.ui.stack.PAIR.has(g.ui.epilogue) and ending_slots.has(g.ui.epilogue))
	assert(g.ui.history.any(func(l):return l[1].contains(ending_slots[g.ui.epilogue])))
	read_back()
	print("ROUTE_PASS choices=",choices," truth=",g.truth," heard=",g.heard," epilogue=",g.ui.epilogue)
	await g.shutdown()
