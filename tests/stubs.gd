extends SceneTree
# Test title input without reading, rotating or creating any player saves.
const Source=preload("res://scripts/main.gd")
var g
var u
var s
var head=false
func _initialize():call_deferred("run")
func key(code):
	var k=InputEventKey.new()
	k.keycode=code
	k.pressed=true
	g._input(k)
func click(point,button=MOUSE_BUTTON_LEFT):
	var e=InputEventMouseButton.new()
	e.position=point
	e.button_index=button
	e.pressed=true
	g._input(e)
func snap(name,n=22):
	if head:
		u.sleeve.develop(u)
		for i in n:await process_frame
		return
	for i in n:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.test/"+name+".png")
func write_slot(id,offset,words):
	var data={"id":id,"time":Time.get_unix_time_from_system()+offset,"version":1,
		"marks":g.mist.marks.get_data(),"history":words,"read":{},"wish":1,
		"heard":false,"truth":true,"praised":false}
	s.write_data(g,data)
func run():
	head=DisplayServer.get_name()=="headless"
	g=Source.new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	g.locked=false
	g.last_bus.install(g)
	u=g.ui
	s=g.saves
	assert(s.pages.is_empty())
	key(KEY_F)
	key(KEY_RIGHT)
	assert(u.title and u.press.cursor!=1)
	s.prefix="user://afterclass06_test_album_"
	g.preview_save=false
	var words=[["赵小满","周远，你是不是没带凳子？"],["周远","没，我跟我爸轮着坐。"],["赵小满","你过来。"],["周远","她把我俩的书包往一边一扒拉，空出半截窗台。"]]
	write_slot("bus",-96807.,[])
	write_slot("dorm",-6642.,words)
	write_slot("stand",-109763.,[["赵小满","我想让她送到站台。"]])
	write_slot("newmate",-83138.,[["广播","眼保健操。"]])
	write_slot("roll",-25001.,[["校内广播","请各班按座次依次退出会场。"]])
	write_slot("newmate",-40000.,[["旁白","损坏的文字不该出现。"]])
	var f=FileAccess.open(s.prefix+"newmate.dat",FileAccess.READ_WRITE)

	f.seek_end(-1)
	var ch=f.get_8()
	f.seek_end(-1)
	f.store_8(255-ch)
	f.close()
	s.scan(g,false)
	assert(s.pages.size()==5 and s.prefix.begins_with("user://afterclass06_test_"))
	assert(s.pages[0].id=="dorm")
	var path=s.prefix+"dorm.dat"
	var before=FileAccess.get_sha256(path)
	await process_frame
	key(KEY_DOWN)
	await snap("hover_resume")
	assert(u.press.cursor==1 and u.sleeve.quotes==words and not u.sleeve.is_back)
	key(KEY_F)
	await snap("print_back",27)
	assert(u.sleeve.turn==1. and u.sleeve.is_back)
	click(u.sleeve.center(u),MOUSE_BUTTON_RIGHT)
	click(u.sleeve.center(u)+Vector2(u.sleeve.row_x(2),142))
	assert(s.index==2)
	click(u.sleeve.center(u)+Vector2(u.sleeve.row_x(0),142))
	assert(s.index==0)
	click(Vector2(0,0),MOUSE_BUTTON_WHEEL_DOWN)
	assert(s.pages[s.index].id=="roll")
	await snap("print_roll",26)
	assert(not u.sleeve.is_back and u.sleeve.quotes.size()==1)
	click(u.sleeve.center(u)+Vector2(-157,256))
	await snap("print_copy")
	assert(s.pages[s.index].id=="newmate" and u.sleeve.duplicate_print and u.sleeve.quotes[0][1]=="眼保健操。")
	click(u.sleeve.center(u)+Vector2(221,248))
	assert(u.sleeve.is_back)
	key(KEY_PAGEUP)
	assert(s.pages[s.index].id=="bus")
	await snap("print_third")
	key(KEY_RIGHT)
	assert(s.pages[s.index].id=="stand")
	await snap("print_plane")
	assert(u.sleeve.chapter==7 and u.sleeve.quotes[0][1]=="我想让她送到站台。")
	key(KEY_LEFT)
	await snap("print_previous")
	assert(u.sleeve.quotes.is_empty())
	key(KEY_PAGEDOWN)
	assert(s.pages[s.index].id=="newmate")
	key(KEY_PAGEDOWN)
	assert(s.pages[s.index].id=="roll")
	key(KEY_HOME)
	key(KEY_M)
	assert(u.album)
	key(KEY_ESCAPE)
	assert(not u.album and u.title and s.index==0)
	await snap("print_hover")
	click(u.sleeve.center(u))
	assert(not u.title and g.phase=="dorm" and u.history==words)
	assert(FileAccess.get_sha256(path)==before)
	print("CONTACT_NAV_PASS ",s.pages.size()," ",g.phase)
	g.score.stop()
	quit()
