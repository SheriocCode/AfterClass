extends RefCounted
# Capture only the live ink at canvas resolution. The separate back buffer
# prevents the map from sampling the world before the HUD has drawn on it.
var copy
var finish
var stock
var leaf=Vector2.ZERO
var age=.0
var page=0

func bind(u):
	copy=BackBufferCopy.new()
	copy.copy_mode=BackBufferCopy.COPY_MODE_DISABLED
	stock=ShaderMaterial.new()
	stock.shader=preload("res://shaders/pencil_map.gdshader")
	finish=ColorRect.new()
	finish.material=stock
	finish.mouse_filter=Control.MOUSE_FILTER_IGNORE
	finish.visible=false
	u.add_child(copy)
	u.add_child(finish)
	finish.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func step(u,dt):
	if not copy:return
	var old=page
	page=0
	if u.home.opened:
		if not u.home.letters and not u.home.sketch.reader.opened:
			page=4
			leaf=u.home.sketch.SIZE*u.home.sketch.fit(u).x.x
	elif u.album and not u.atlas.invites.active and not u.atlas.ink.active:
		page=3 if (u.atlas.county.active or u.atlas.near.active) else (2 if u.atlas.campus else 1)
		leaf=Vector2(1504,817)
	if page!=old:
		age=.0
		finish.visible=page>0
		copy.copy_mode=BackBufferCopy.COPY_MODE_VIEWPORT if page>0 else BackBufferCopy.COPY_MODE_DISABLED
	if not page:return
	age=minf(.31,age+dt)
	stock.set_shader_parameter("leaf",leaf)
	stock.set_shader_parameter("canvas",u.size)
	stock.set_shader_parameter("spine",337. if page==1 else 0.)
	stock.set_shader_parameter("seed",.41 if page==4 else 2.78)
	stock.set_shader_parameter("lifted",1.-smoothstep(.0,.31,age) if u.bob and not u.dim_flash else .0)

func base(u):
	# Subdued desk around the paper. The ink area is opaque even when a
	# window behind it is bright, so nothing appears beneath the lettering.
	u.draw_rect(Rect2(Vector2.ZERO,u.size),Color("1b1716a6"))
	if page:u.draw_rect(Rect2((u.size-leaf)*.5,leaf),Color("121112"))
