extends RefCounted
# A short centreline with spurs. Only steer toward the next visible segment.
# The bridge, double gate and stairway all have enough room to pass each other.
var graph=AStar3D.new()
var passing=.0
var yield_spot=Vector3.ZERO
var node=0
var goal=0
var pace=0.
var aim=Vector3.ZERO
var direction=Vector3.ZERO
const MARKS=[
	[0,.0,12.12],[-.71,0,8.481],[-.71,0,1.035],[-.78,0,-3.675],
	[.453,0,-5.43],[.653,0,-13.78],[.745,0,-16.842],[.745,9.9,-39.713],
	[2.897,9.9,-41.515],[5.967,9.9,-41.634],[1.832,9.9,-44.187],
	[2.393,0,10.748],[4.82,0,10.995],[3.418,0,7.846],[5.049,0,13.259],
	[-2.519,0,-5.466],[-4.026,0,-5.463],[-5.277,0,-7.278],[-7.941,0,-7.529],
	[-5.537,0,-3.395],[-8.143,0,-3.108],[-2.18,9.9,-41.747],[-3.371,9.9,-45.024],
	[.682,2.655,-22.901],[.712,4.95,-28.], [.732,7.65,-34.],[.696,0,-9.045],
	[-.441,0,4.711],[2.887,0,14.144],[-1.229,0,15.06],
	[-6.308,0,-2.336],[-6.308,0,-.631],[-6.308,0,.287],[-4.697,0,.346],[-8.432,0,.269],[-10.749,0,.257],
	[-8.766,0,-8.433],[-8.765,.235,-9.866],[-8.765,.235,-11.861],[-10.224,.235,-11.887],
	[-11.766,.235,-12.666],[-7.618,.235,-11.737],[-7.54,.235,-13.133],[-6.136,.235,-13.261],
	[-7.299,.235,-10.931],[-5.55,.235,-10.976],
	[.711,0,-7.34],[2.602,0,-7.34],[4.11,0,-7.34],[6.451,0,-7.285],[8.264,0,-7.274],
	[7.263,0,-9.842],[4.673,0,-9.434],[5.462,0,-5.708],[8.024,0,-5.413],[9.497,0,-10.847]]

const LINKS=[[0,1,27,2,3,4,46,26,5,6,23,24,25,7,8,9],[7,21,22],[8,10],[0,11,12,14,28,0],[1,13,12],[1,11,13],[0,29],[4,15,16,17,18],[16,19,20],[17,19],[18,20],[19,30,31,32,33],[20,30],[32,34,35],
	[18,36,37,38,39,40],[38,41,42,43],[41,44,45],
	[46,47,48,49,50,51,52,48,53,49,51,55],[50,54]]

func _init(marks=MARKS,links=LINKS):
	for i in marks.size():
		var item=marks[i]
		graph.add_point(i,Vector3(item[0],item[1],item[2]))
	for row in links:
		for i in range(1,row.size()):graph.connect_points(row[i-1],row[i])

func start(g,base,p):
	passing=.0
	pace=.0
	g.girl.stride=.0
	g.girl.position=base+p
	var look=g.player.position-g.girl.position
	g.girl.rotation.y=atan2(look.x,look.z)
	g.girl.update_contact()
	node=graph.get_closest_point(p)
	goal=node
	aim=p

func stop(g):
	g.girl.stride=0.
	if g.girl.rig:g.girl.stand(true)

# She can be the first one through a doorway. Reserve shoulder room
# when the player walks straight toward her, then rejoin the path.
func make_room(g,dt):
	passing=maxf(.0,passing-dt)
	var dir=g.player.velocity*Vector3(1.,.0,1.)
	# After a collision Godot projects velocity onto the tangent. Keep
	# the attempted direction so turning around in a doorway still works.
	if dir.length()<.42 and g.ui.caption=="":
		var x=float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A))
		var z=float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))
		dir=g.player.basis*Vector3(x,.0,z)
	var now=g.girl.position
	var gap=now-g.player.position
	if passing<=.0 and gap.length()<1.531 and dir.length()>.414 and absf(gap.y)<.254:
		dir=dir.normalized()
		var side=Vector3(-dir.z,.0,dir.x)
		var offset=side.dot(gap)
		if absf(offset)<.486 and gap.dot(dir)>.0:
			var world=g.get_world_3d().direct_space_state
			# At the basket two people only just fit. Test a shoulder turn if
			# there is no space for a whole step on either side.
			for width in [.585,.413]:
				for signum in ([1.,-1.] if offset>=.0 else [-1.,1.]):
					var shift=side*(signum*width-offset)
					var clear=true
					for k in [-.159,.0,.159]:
						var a=now+Vector3.UP*.83+dir*k
						var ray=PhysicsRayQueryParameters3D.create(a,a+shift+side*(signum*.212))
						ray.exclude=[g.player.get_rid()]
						if not world.intersect_ray(ray).is_empty():clear=false;break
					if not clear:continue
					passing=1.15
					yield_spot=now+shift
					break
				if passing>.0:break
	if passing<=.0:return false
	var step=now.move_toward(yield_spot,dt*1.872)
	g.girl.position=step
	g.girl.stride=move_toward(g.girl.stride,minf(1.,step.distance_to(now)*42.),dt*5.62)
	g.girl.steps+=step.distance_to(now)*5.798
	g.girl.update_contact()
	pace=.0
	if gap.length()>1.888:passing=.0
	return true

func walk(g,base,dt):
	if make_room(g,dt):return
	var girl=g.girl
	var current=girl.position-base
	var foot=g.player.position-base
	var gap=foot.distance_to(current)
	var closest=graph.get_closest_point(foot)
	if gap>3.074 or (gap>2.377 and closest!=goal):
		goal=closest
	var dist=current.distance_to(aim)
	if dist<.144:
		var path=graph.get_id_path(node,goal)
		if path.size()>1:
			node=path[1]
			aim=graph.get_point_position(node)
	var delta=aim-current
	var go=gap>1.363 and delta.length()>.091
	var desired=clampf(gap*.628,.78,2.726) if go else .0
	var stride=dt*pace
	var toward=delta.normalized() if go else (foot-current).normalized()
	if toward.length_squared()>.01:
		var yaw=atan2(toward.x,toward.z)
		girl.rotation.y=lerp_angle(girl.rotation.y,yaw,1.-exp(-dt*6.48))
		if absf(angle_difference(yaw,girl.rotation.y))>1.04:desired=0.
	pace=move_toward(pace,desired,dt*6.062)
	if go:
		girl.position=girl.position.move_toward(base+aim,stride)
		girl.update_contact()
	girl.stride=move_toward(girl.stride,minf(1.,pace*.756),dt*6.)
	girl.steps+=stride*4.972
