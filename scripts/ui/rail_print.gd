extends RefCounted
# A keepsake redraws the same 49 pages from the stored pencil line. The
# bookmark holds no frames, screen captures or references to the old desk.
const Picture=preload("res://scripts/ui/rail_picture.gd")
const Road=Picture.Road
const Pause=1.22
const RATE=9.
const LAST=Road.LAST
var screen
var picture
var road=Road.new()
var current=-1
var elapsed=.0
var playing=false

func load_note(g):
	road.set_story(g.read.rail_story)
	if not screen:
		screen=Picture.canvas(g,g.ui)
		picture=screen.get_child(0)
	picture.set_names(g.read)
	current=-1
	reset()
	return screen.get_texture()

func show_page(leaf):
	if current==leaf:return
	current=leaf
	picture.paint("run",leaf,road)
	screen.render_target_update_mode=SubViewport.UPDATE_ONCE

func reset():
	if not screen:return
	playing=true
	elapsed=.0
	show_page(road.meet)

func adjust(key):
	if key==KEY_SPACE:
		playing=not playing
		elapsed=current/RATE
	else:
		playing=false
		show_page(posmod(current+(-1 if key==KEY_UP else 1),LAST+1))
		elapsed=current/RATE

func step(dt):
	if not playing:return
	elapsed=fposmod(elapsed+dt,(LAST+1)/RATE+Pause)
	show_page(mini(floori(elapsed*RATE),LAST))
