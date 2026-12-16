extends "res://tests/byway.gd"

func phone(reply):
	g.saves.restore(g,"nightline")
	await skip(4)
	aim("nightline",g.eve.HERE+Vector3(.741,0,-.945))
	tap(KEY_E)
	await talk()
	assert(u.options.size()==2)
	tap(KEY_2)
	await talk()
	var tray=family.story.spoon
	assert(tray==u.game and g.eve.pieces.SugarTin.visible)
	if reply==-1:
		tap(KEY_F)
		await skip(135)
	else:
		if reply==0:
			await skip(104)
			await snap("keys")
		for n in reply:
			tap(KEY_E)
			await skip(9)
		if reply<4:tap(KEY_X)
	assert(tray.mode=="reply")
	await skip(267)
	await talk()
	assert(not u.game and g.eve.lit and g.phase=="firelight")
	assert(g.read.lane_beats.size()==(4 if reply<0 else reply))
	assert(g.read.lane_duet==(reply<0))
	assert(g.saves.read_page("firelight").read.lane_beats==g.read.lane_beats)
	assert(g.eve.pieces.EveReceiver.visible and not g.eve.pieces.SugarTin.visible)
	assert(tray.valid(g.read))

func test():
	spawn()
	u.title=false
	family.active=true
	g.saves.prefix=PREFIX+"bei_"
	g.read["eve_envelope"]=true
	for count in [0,1,2,3,4,-1]:
		await phone(count)
	assert(u.history.any(func(h):return h[1].contains("把饭盒敲响")) or u.history.any(func(h):return h[1].contains("全搁她那头响")))
	assert(u.history.any(func(h):return h[1].contains("刮盘底")))
	assert(g.read.lane_beats[3]>957)
	var beats=g.read.lane_beats
	var tone=family.story.spoon.Foley
	var snd=g.snd
	tone.repeat(snd,beats)
	var sample=snd.bank[tone.ECHO]
	assert(sample.get_length()>2.04 and sample.get_length()<2.26)
	var distinct={}
	for instrument in [tone.TIN,tone.PHONE,tone.BOARD,tone.ECHO]:
		var wave=snd.bank[instrument]
		assert(wave.loop_mode==AudioStreamWAV.LOOP_DISABLED and wave.get_length()>.38)
		distinct[hash(wave.data)]=true
	assert(distinct.size()==4)
	tap(KEY_J)
	tap(KEY_4)
	tap(KEY_E)
	await frames(6)
	bind_scene()
	await talk()
	assert(family.active and not g.eve.running and u.options.size()==2 and not u.side_trip)
	tap(KEY_2)
	await talk()
	assert(g.phase=="village" and g.read.has("north_shift") and g.read.lane_beats==beats)
	assert(g.saves.prefix==PREFIX+"bei_")
	await jump(4)
	var p=g.north.P+Vector3(-10.586,.0,.212)
	g.place(p,g.spots.patch_tins[0])
	await skip(6)
	aim("patch_tins",g.player.position)
	tap(KEY_E)
	await talk()
	assert(u.game==g.garden.phone and u.history.any(func(h):return h[1].contains("她的意思是，给我留一碗")))
	assert(sample.data==g.snd.bank[tone.ECHO].data)
	tap(KEY_F)
	await talk()
	assert(u.options.size()==2)
	tap(KEY_2)
	await talk()
	aim("video_call",g.north.P+Vector3(-6.839,0.,-7.189))
	tap(KEY_E)
	await talk()
	assert(u.options.size()==2 and u.history.any(func(h):return h[1].contains("放假前就算准")))
	tap(KEY_1)
	await talk()
	assert(g.read.has("north_secret") and u.history.any(func(h):return h[1].contains("练习册翻到")))
	await jump(9)
	aim("husk_dial",g.north.P+Vector3(-7.708,0,-7.113))
	tap(KEY_E)
	await talk()
	assert(u.history.any(func(h):return h[1]=="你那碗。"))
	tap(KEY_J)
	tap(KEY_F)
	await snap("kept")
	tap(KEY_J)
	tap(KEY_J)
	print("KITCHEN_PASS 6 patterns, resumed, July replay, afternoon call")
	await g.shutdown()
