extends RefCounted
# Two equal-power decks follow whole scenes. The receiver auditions a song
# on a separate player while the score is inaudible but still in time.
const Book=preload("res://scripts/chapters/timetable.gd")
const TAIL=6.26
const PATH="user://afterclass06_sound.cfg"
const TITLES=["县中末班车","两个瓶盖","后座","无人缺席","拆掉一页挂历","放学以后"]
const SONGS=["Terminus","TwoCaps","Backseat","Vacant","FirstSnow","OpenGate"]
static var ALL=SONGS+["BeforeBell","NorthLane","CarbonCopy","WaterThread"]
const SCENES=["自习铃以前","北巷的杏","复写纸","水桥"]
const CHAPTER=["bus0","class6","soda1","night8","bike2","meeting3","meeting3","class6","open5","open5"]
const PLAYLISTS={"bus0":[0,6],"class6":[6,1,9],"soda1":[1,2,6],"night8":[8,3],
	"bike2":[2,6,1],"meeting3":[3,8],"snow4":[4,6],"village7":[7,9,2],"kite9":[9,7],"open5":[5,6,0]}
const CHANNELS=[786,834,888,937,986,1042]
const STATION=["车载广播","失物招领","点歌台","试音","夜班车","毕业留言"]
var deck=[]
var wave_cache={}
var listener
var noise
var levels=[0.,0.]
var slot=-1
var last=""
var score_on=true
var adjusted=false
var volume=9
var allowed=false
var radio_id=-1
var can_write=false
var track=-1
var scenes={}
var fade=.68
var mix_level=-12.7
var receiver_trim=.0
var number=0

func prepare(g):
	can_write=true
	for arg in OS.get_cmdline_user_args():
		if arg in ["--photos","--shots","--check-saves","--route","--west","--before","--after","--review-test","--sound-check","--hall-test","--exercise"]:
			can_write=false
	if g.preview_save and g.origin==null:can_write=false
	allowed=AudioServer.get_driver_name()!="Dummy"
	for i in Book.CHAPTERS.size():
		for id in Book.CHAPTERS[i].split(" ",false):scenes[id]=CHAPTER[i]
	if deck.is_empty():
		for i in 2:deck.append(bus(g,true))
	else:settle(g)
	listener=bus(g,true)
	noise=bus(g,true)
	var cfg=ConfigFile.new()
	if can_write and cfg.load(PATH)==OK:
		score_on=cfg.get_value("listen","music",true)==true
		volume=clampi(int(cfg.get_value("listen","volume",9)),0,10)
		g.bob=cfg.get_value("eye","bob",true)==true
		g.memory_mode=cfg.get_value("eye","lens",true)==true
		var hem=cfg.get_value("eye","pocket",1)
		if hem is int and hem in [0,1,2]:g.ui.pocket.mode=hem
		g.ui.large=cfg.get_value("eye","large",false)==true
		g.ui.dim_flash=cfg.get_value("eye","dim_flash",true)==true
		g.sens=clampf(float(cfg.get_value("eye","sensitivity",1.)),.3,2.2)
	set_levels(g)

func bus(g,always):
	var p=AudioStreamPlayer.new()
	g.add_child(p)
	p.process_mode=Node.PROCESS_MODE_ALWAYS if always else Node.PROCESS_MODE_PAUSABLE
	p.volume_db=-80.
	return p

func set_levels(g):
	g.ui.bob=g.bob
	g.ui.film=g.memory_mode
	g.ui.sensitivity=g.sens
	g.ui.lens.set_shader_parameter("memory",1. if g.memory_mode else 0.)
	# Godot's in-game master mix only. Never touch the system's volume.
	AudioServer.set_bus_mute(0,volume==0)
	AudioServer.set_bus_volume_db(0,-80. if volume==0 else linear_to_db(pow(volume/10.,1.42)))

func store_settings(g):
	adjusted=true
	set_levels(g)
	if not can_write:return
	var cfg=ConfigFile.new()
	cfg.set_value("listen","music",score_on)
	cfg.set_value("listen","volume",volume)
	cfg.set_value("eye","bob",g.bob)
	cfg.set_value("eye","lens",g.memory_mode)
	cfg.set_value("eye","large",g.ui.large)
	cfg.set_value("eye","pocket",g.ui.pocket.mode)
	cfg.set_value("eye","dim_flash",g.ui.dim_flash)
	cfg.set_value("eye","sensitivity",g.sens)
	if cfg.save(PATH)!=OK:g.ui.tip("设置本次有效，没能写进硬盘。",3.)

func copy_preferences(another,g):
	volume=another.score.volume
	score_on=another.score.score_on
	g.sens=another.sens
	g.bob=another.bob
	g.memory_mode=another.memory_mode
	g.ui.dim_flash=another.ui.dim_flash
	g.ui.large=another.ui.large
	g.ui.pocket.mode=another.ui.pocket.mode
	set_levels(g)

func wave(id):
	if wave_cache.has(id):return wave_cache[id]
	var raw=FileAccess.get_file_as_bytes("res://assets/music/"+ALL[id]+".wav")
	# All cues are standard stereo 16-bit PCM from the offline suite.
	if raw.size()<44 or raw.decode_u32(24)!=24000 or raw.decode_u16(22)!=2 or raw.decode_u16(34)!=16 or raw.decode_u32(40)!=raw.size()-44:
		push_error("Unexpected sound file "+ALL[id])
		return null
	var song=AudioStreamWAV.new()
	song.format=AudioStreamWAV.FORMAT_16_BITS
	song.mix_rate=24000
	song.stereo=true
	song.data=raw.slice(44)
	# Keep the audio thread supplied even if a 3D scene takes longer than the
	# crossfade to load. A normal play-through queues the next piece earlier.
	song.loop_begin=0
	song.loop_end=int((raw.size()-44)/4.)
	song.loop_mode=AudioStreamWAV.LOOP_FORWARD
	wave_cache[id]=song
	# Two decks + a receiver is the maximum simultaneous polyphony.
	if wave_cache.size()>3:wave_cache.erase(wave_cache.keys()[0])
	return song

func program(g):
	if g.ui.final:
		var chosen=g.read.get("frequency",-1)
		if chosen is int and chosen>=0 and chosen<SONGS.size():return "credits"+str(chosen)
		return "open5"
	if g.ui.title:return "bus0"
	if g.phase in ["halfstorey","gatehouse","father","saddle","gate","northyard","snowcut","nightline","firelight","yardmeal","midnight"]:return "snow4"
	if g.phase in ["bags","swipe","walkout"]:return "night8"
	if g.phase in ["moonoven","village","bridge","north_lane","apricot","hill","oldfair","longstreet","beanmorning","waterlane","backhill","homebus","send_home"]:return "village7"
	if g.phase=="stand":return "kite9"
	# All actions within a scene (including modal games and unvoiced replies)
	# inherit its score. Only a narrative transition changes the programme.
	return scenes.get(g.phase,last if last!="" else "bus0")

func station(cue):
	if cue.begins_with("credits"):return [int(cue.right(1))]
	return PLAYLISTS[cue]

func source(n):
	return deck[n].stream if n>=0 and deck[n].playing else null

func start_track(id,seconds):
	if slot>=0 and source(slot) and track==id and deck[slot].get_playback_position()<deck[slot].stream.get_length()-TAIL:
		return
	var old=slot
	var next=1 if slot==0 else 0
	var song=wave(id)
	if not song:return
	# Keep a still-audible tail when an action backs out of a scene quickly.
	if old>=0 and source(old) and source(next) and levels[next]>levels[old]:
		if deck[next].stream==song and deck[next].get_playback_position()<song.get_length()-TAIL:
			track=id
			slot=next
			fade=seconds
			return
		next=slot
	track=id
	slot=next
	fade=seconds
	var p=deck[next]
	p.stop()
	p.stream=song
	p.volume_db=-74.
	levels[next]=0.
	p.play()

func step(g,dt):
	if not allowed or deck.is_empty():return
	var cue=program(g)
	var tracks=station(cue)
	if cue!=last:
		last=cue
		number=0
		if score_on:start_track(tracks[0],2.37 if source(slot) else .63)
	if score_on:
		if not source(slot):
			start_track(tracks[number],.48)
		elif deck[slot].get_playback_position()>=deck[slot].stream.get_length()-TAIL:
			number=(number+1)%tracks.size()
			start_track(tracks[number],TAIL-.57)
	# Master, dialogue and receiver trims are deliberately independent. Never
	# restart an instrument to duck it under a line of text, a map or a footstep.
	var tune=g.ui.pass_card.tuner.active
	var target=-10.4 if g.ui.title or g.ui.final else (-15.35 if track in [3,8] else -12.9)
	if g.west.active:target-=2.7
	if g.ui.caption!="":target-=1.7
	if g.report.dialing:target-=3.6
	if g.ui.journal.beat>=0 or g.ui.game==g.booth.keys or not g.booth.memory.tape.is_empty():target-=6.8
	if g.ui.paused and not tune:target-=1.3
	mix_level=lerpf(mix_level,target,1.-exp(-dt*3.8))
	receiver_trim=move_toward(receiver_trim,1. if tune else 0.,dt*(3.6 if tune else 2.34))
	for i in 2:
		var p=deck[i]
		if not p.playing:continue
		var foreground=score_on and i==slot
		levels[i]=move_toward(levels[i],1. if foreground else 0.,dt/(fade if score_on else .37))
		if levels[i]<=.0001 and not foreground:
			p.stop()
			continue
		var gain=sin(levels[i]*PI*.5)*maxf(.001,cos(receiver_trim*PI*.5))
		p.volume_db=mix_level+linear_to_db(maxf(.0001,gain))

# M opens the selected memory in another instance of the game. Keep the two
# game music players in the tree during its construction, then move ownership.
# The room's sounds remain with that room. Neither scene keeps the other's nodes.
func hand_off(g,destination):
	if not allowed or deck.is_empty():return
	for p in destination.deck:
		p.stop()
		p.queue_free()
	destination.deck=deck
	deck=[]
	for p in destination.deck:p.reparent(g.get_tree().root)
	destination.wave_cache=wave_cache
	wave_cache={}
	destination.slot=slot
	destination.last=last
	destination.levels=levels
	levels=[0.,0.]
	destination.track=track
	destination.number=number
	destination.fade=fade
	destination.mix_level=mix_level
	destination.score_on=score_on
	destination.volume=volume
	destination.receiver_trim=receiver_trim

func settle(g):
	for p in deck:
		if p.get_parent()!=g:
			p.reparent(g)
			p.stream_paused=false

func dial(g,id,quality,interference):
	if not allowed:return
	if not noise.stream:
		if not g.snd.bank.has("hiss"):g.snd.bank.hiss=g.snd.synth("hiss")
		noise.stream=g.snd.bank.hiss
	if not noise.playing:noise.play()
	noise.pitch_scale=.96+.19*interference
	noise.volume_db=lerpf(-16.,-51.,quality)
	if id!=radio_id:
		listener.stop()
		radio_id=id
		if id>=0:
			listener.stream=wave(id)
			if listener.stream:listener.play()
	if id>=0:
		listener.volume_db=-10.6+linear_to_db(maxf(.0001,quality))
		listener.pitch_scale=1.-.067*(1.-quality)

func silence_receiver():
	if listener:listener.stop()
	if noise:noise.stop()
	radio_id=-1

func stop():
	silence_receiver()
	for p in deck:p.stop()
