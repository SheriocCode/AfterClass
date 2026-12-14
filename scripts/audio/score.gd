extends RefCounted
# The bus, a pair of bottle caps and graduation share three notes. Music
# only enters on these beats. Leave dialogue, mini-games and free walks air.
const PATH="user://afterclass06_sound.cfg"
const TITLES=["和平街末班车","两个瓶盖","后座","无人缺席","拆掉一页挂历","放学以后"]
const SONGS=["Terminus","TwoCaps","Backseat","Vacant","FirstSnow","OpenGate"]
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
var backdrop=false

func prepare(g):
	can_write=true
	for arg in OS.get_cmdline_user_args():
		if arg in ["--photos","--shots","--check-saves","--route","--west","--before","--after","--review-test","--sound-check","--hall-test","--exercise"]:
			can_write=false
	if g.preview_save and g.origin==null:can_write=false
	allowed=AudioServer.get_driver_name()!="Dummy"
	for i in 2:deck.append(bus(g,false))
	listener=bus(g,true)
	noise=bus(g,true)
	var cfg=ConfigFile.new()
	if can_write and cfg.load(PATH)==OK:
		score_on=cfg.get_value("listen","music",true)==true
		volume=clampi(int(cfg.get_value("listen","volume",9)),0,10)
		g.bob=cfg.get_value("eye","bob",true)==true
		g.memory_mode=cfg.get_value("eye","lens",true)==true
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
	set_levels(g)

func wave(id):
	if wave_cache.has(id):return wave_cache[id]
	var raw=FileAccess.get_file_as_bytes("res://assets/music/"+SONGS[id]+".wav")
	# All cues are standard stereo 16-bit PCM from tools/v06/music.py.
	if raw.size()<44 or raw.decode_u32(24)!=24000 or raw.decode_u16(22)!=2 or raw.decode_u16(34)!=16 or raw.decode_u32(40)!=raw.size()-44:
		push_error("Unexpected sound file "+SONGS[id])
		return null
	var song=AudioStreamWAV.new()
	song.format=AudioStreamWAV.FORMAT_16_BITS
	song.mix_rate=24000
	song.stereo=true
	song.data=raw.slice(44)
	wave_cache[id]=song
	# Two decks + a receiver is the maximum simultaneous polyphony.
	if wave_cache.size()>3:wave_cache.erase(wave_cache.keys()[0])
	return song

func program(g):
	if g.ui.final:
		var chosen=g.read.get("frequency",-1)
		if chosen is int and chosen>=0 and chosen<SONGS.size():return "credits"+str(chosen)
		return "open5"
	if g.ui.title or g.phase in ["stop","alight"]:return "bus0"
	if g.phase in ["duty","erase","soda"]:return "soda1"
	if g.phase in ["ride","downhill","palace","paper"]:return "bike2"
	if g.phase in ["window","four","five","home"]:return "meeting3"
	if g.phase in ["father","saddle","gate"]:return "snow4"
	if g.phase in ["goodbye","lastdesk","lastglass"]:return "open5"
	return ""

func step(g,dt):
	if not allowed or g.get_tree().paused:return
	# A visit to the rain corridor is allowed at almost any time. Stop
	# advancing the two decks there to preserve the exact note on return.
	if backdrop!=g.west.active:
		backdrop=g.west.active
		for p in deck:
			if p.playing:p.stream_paused=backdrop
	if backdrop:return
	var cue=program(g) if score_on else ""
	if cue!=last:
		last=cue
		if cue=="":
			track=-1
		else:
			track=int(cue.right(1))
			slot=1 if slot==0 else 0
			deck[slot].stop()
			deck[slot].stream=wave(track)
			deck[slot].volume_db=-80.
			levels[slot]=0.
			if deck[slot].stream:deck[slot].play()
	var duck=4.7 if g.ui.caption!="" else 0.
	var gain=-10.3 if g.ui.title or g.ui.final else (-16.8 if track==3 else -13.6)
	for i in 2:
		if not deck[i].playing:continue
		var front=i==slot and track>=0 and score_on
		levels[i]=move_toward(levels[i],1. if front else 0.,dt*(2.97 if front else .692))
		if levels[i]<=.0001:
			deck[i].stop()
		else:
			var target=gain-duck+linear_to_db(levels[i])
			deck[i].volume_db=lerpf(deck[i].volume_db,target,1.-exp(-dt*25.))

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
