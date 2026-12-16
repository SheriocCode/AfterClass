extends RefCounted
# Linked to the shop-front graph at 1, 4 and 6. Streets, passage,
# old garages and flour shop all share one walkable coordinate system.
const P=Vector3(3800.,.0,.0)
const WALK=[
	[-8.914,.0,6.665],[-4.873,.0,6.878],[-4.173,.0,8.885],[.101,.0,6.67], # 26..29
	[.043,.0,9.479],[.148,.0,13.449],[.107,.0,17.429],[-2.28,.0,18.436],
	[-5.218,.0,18.221],[-6.426,.0,19.147],[3.97,.0,6.662],[4.067,.0,9.311],
	[3.983,.0,11.638],[4.297,.0,13.349],[4.076,.0,15.164],[4.066,.0,17.39],
	[5.682,.0,18.512],[7.033,.0,18.246],[6.68,.0,11.654],[8.304,.0,11.786],
	[6.587,.0,14.019],[8.155,.0,14.054],[9.582,.0,6.591],[7.484,.0,8.778],
	[-1.744,.0,8.775],[1.951,.0,9.288],[1.793,.0,19.341],[-1.555,.0,20.064]]
const CONNECTIONS=[[1,26,27,29,36,48,7],[4,29,30,31,32,33,34,35],[27,28,50,30,51,37],
	[6,36,37,38,39,40,41,42,43],[36,49,48],[38,44,45],[39,46,47],[32,41],[32,52,53,33],[41,52]]
const FENCE=[
	[-11.997,8.896,7.941,.241],[12.088,9.448,5.246,.33],
	[-8.277,15.426,.232,12.933],[9.567,15.322,.282,12.518],
	[-4.914,12.966,6.979,5.972],[.138,21.3,18.772,.289],
	[1.756,12.956,.291,5.909],[2.367,10.106,1.572,.239],[7.164,10.079,4.889,.252],
	[2.42,15.793,1.526,.28],[7.144,15.797,4.886,.266],[2.254,12.918,.68,4.211],
	[7.226,12.912,3.979,1.149],[6.69,14.843,2.532,.467],[8.833,11.086,.812,1.421],
	[-7.226,16.859,1.317,.906],[-3.482,16.316,2.644,.387],
	[-3.613,20.462,1.913,.744],[-3.469,21.072,1.952,.417],
	[2.44,21.113,1.867,.497],[5.372,20.011,.786,.739],[8.546,20.368,.672,.629],
	[8.169,18.211,.535,.539],[9.122,18.314,.837,3.866]]
const ANCHOR=Vector3(5.382,7.891,20.037)
const BOTTOM=.429
const FLOOR=[BOTTOM,3.611,6.389]
const STONE=Vector3(-.949,.021,18.291)
const TWO=Vector3(-.821,.021,18.439)
const GRID=Vector3(-1.537,.017,18.439)
const TOSS=Vector3(.442,.0,18.62)
const NEAR=Vector3(5.323,.0,16.687)
const PITCH=.718
const HALF=.375
var root
var parts={}
var rope
var shadow
var steam=[]
var slippers=[]
var tile
var woven
var bags=[]
var curtains=[]
var shut=[]
var glows=[]
var now=.0
var knock=.0
var rail=0
var heat=.0
var rustle=.0

static func row(j,side=0):
	return GRID+Vector3(-j*PITCH,.0,-side*HALF)

func build(g,street):
	if root:return
	var w=g.room
	root=w.load_set("FlourYard08")
	street.root.add_child(root)
	for child in root.find_children("*","MeshInstance3D",true,false):parts[child.name]=child
	for block in FENCE:w.solid(P.x+block[0],1.61,block[1],block[2],3.6,block[3])
	w.solid(P.x+.62,-.143,14.666,18.254,.284,14.123)
	for line in [
		["粮  站  宿  舍",.113,2.65,9.738,.249,"d2c9ab"],
		["二号",-4.904,1.762,9.821,.115,"c5c2b3"],["一号",-2.681,1.76,9.821,.112,"d4c9be"],["三号",-7.126,1.76,9.821,.116,"bdbcb3"],
		["馍  房      ·      来  面  加  工",6.067,2.821,9.857,.339,"dbc193"],
		["早 六 点",2.418,1.79,9.912,.102,"d8d9b6"],["下 午",2.42,1.463,9.91,.105,"d7d2b2"],["三 点",2.42,1.254,9.912,.137,"d2c29e"],
		["二",6.407,4.131,21.161,.167,"daceaa"],["三",6.407,6.897,21.161,.169,"ded8ba"]]:
		var tag=w.ink(line[0],line[1],line[2],line[3],line[4],line[5],PI,.0,root)
		tag.font=g.ui.press.hand if line[4]<=.24 else g.room.serif
	w.ink("笼屉用完送回",7.391,2.884,16.065,.185,"e3d3af",.0,.0,root).font=g.ui.press.hand
	for spec in [[.112,2.193,13.182,.321],[2.693,2.198,12.941,.781],[5.644,2.201,13.36,.718],[8.679,2.11,13.063,.626]]:
		w.lamp(spec[0],spec[1],spec[2],spec[3],"ffdb98",4.43,root)
	woven=parts.Wicker
	tile=parts.PorcelainTile
	for j in 2:
		slippers.append(parts["CanvasShoe"+str(j)])
		bags.append(parts["Bundle"+str(j)])
		var curtain=parts["Apron"+str(j)]
		curtains.append(curtain)
		shut.append(curtain.position)
		glows.append(w.lamp(5.382,4.131+j*2.778,20.258,.153,"f7ce8a",3.271,root))
	rope=w.pivot(Vector3.ZERO,root)
	var mesh=MeshInstance3D.new()
	var line=CylinderMesh.new()
	line.top_radius=.012
	line.bottom_radius=.012
	line.height=1.
	line.rings=1
	line.radial_segments=7
	mesh.mesh=line
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("5e4b32")
	mesh.material_override=mat
	rope.add_child(mesh)
	for i in 18:steam.append(street.shape(w,Vector3.ZERO,Vector3.ONE,Color("d8d3c522")))
	shadow=street.shape(w,Vector3(5.393,.01,19.96),Vector3(1.421,.009,1.121),Color("281f164b"))
	for a in [[7.24,12.86,4.39,1.886],[-3.437,16.488,2.517,.681],[6.659,14.826,2.784,.792],[8.131,18.23,1.578,2.331],[-3.53,20.63,2.341,1.33]]:
		street.shape(w,Vector3(a[0],.013,a[1]),Vector3(a[2],.009,a[3]),Color("1a1b174d"))
	preload("res://scripts/audio/steam_whistle.gd").bake(g.snd)

func enter(g):
	build(g,g.town.lane)
	knock=.0
	rail=0
	heat=.0
	rustle=.0
	set_load(g.read.get("town_baskets",[]))
	lift(BOTTOM,.0,.0)
	tile.position=STONE
	tile.rotation=Vector3.ZERO
	for shoe in slippers:shoe.hide()

func set_load(visited):
	for i in 2:bags[i].visible=i+2 in visited

func lift(y,x,roll):
	woven.position=Vector3(ANCHOR.x+x,y,ANCHOR.z)
	woven.rotation.z=roll
	for bag in bags:bag.transform=woven.transform
	var bottom=woven.transform*Vector3(.0,.572,.0)
	var normal=ANCHOR-bottom
	rope.position=(ANCHOR+bottom)*.5
	rope.basis=Basis(Vector3.BACK,atan2(-normal.x,normal.y))*Basis.from_scale(Vector3(1.,normal.length(),1.))
	shadow.position.x=woven.position.x
	shadow.material_override.albedo_color=Color(.13,.11,.08,.175-.109*smoothstep(.1,4.,y))

func ring(g,i):
	rail=i
	knock=2.316
	g.snd.fx("basket_tap",-11.,1.07 if i==2 else .821,P+ANCHOR-Vector3.UP*(ANCHOR.y-FLOOR[i-1]))

func tick(g,dt):
	now+=dt
	knock=move_toward(knock,.0,dt)
	for i in 2:
		var a=sin(PI*knock/2.316) if rail==i+2 else .0
		curtains[i].position=shut[i]+Vector3(.938*a,.024*a,.0)
		glows[i].light_energy=.084+.816*a
	var near=(g.player.position-P).distance_to(Vector3(6.513,1.715,12.902))
	var state=smoothstep(.0,1.,heat)
	heat=move_toward(heat,.0,dt*.42)
	for i in steam.size():
		var v=steam[i]
		v.visible=near<17.
		if not v.visible:continue
		var t=fposmod(now*(.518+.017*i)+.616*i,1.)
		var p=now*.497+2.434*i
		v.position=Vector3((5.907 if i%2 else 6.86)+.213*cos(p)+t*.082,1.19+.21*(i%2)+1.276*t,12.895+.167*sin(p))
		v.scale=Vector3(.261+t*.775,.172+t*.979,.205+.827*t)*(1.+.67*state)
		v.material_override.albedo_color=Color(.911,.853,.718,(.061+.15*state)*sin(t*PI))
	if g.ui.game or g.focusing:return
	rustle-=dt
	if near<3.1 and rustle<=0.:
		g.snd.fx("warm_air",-19.,.963,P+Vector3(6.417,1.429,12.918))
		rustle=4.429
