extends RefCounted
# A square folded on two axes and one diagonal. The nine cut sites live
# on the edges of the eighth. This is the sole source for the shadow mesh,
# the paper under the cursor, the exercise book and the July window.
const TIPS=[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE]
const SPANS=[.194,.488,.803]
const GRANDMA=[1,2,1, 2,3,2, 0,1,3]
const LEAF=[2,1,0, 1,2,1, 0,3,1]
const ZERO=[0,0,0, 0,0,0, 0,0,0]
const NAMES=["不剪","尖角","月牙","双瓣"]
const PROFILE=[[],[[-1.,0.],[.0,1.],[1.,.0]],
	[[-1.,.0],[-.917,.317],[-.739,.695],[-.352,.899],[0.,1.],[.377,.912],[.694,.701],[.908,.369],[1.,.0]],
	[[-1.,.0],[-.933,.63],[-.75,.89],[-.51,1.],[-.282,.913],[-.038,.515],[.31,.953],[.528,.978],[.779,.848],[.938,.633],[1.,.0]]]

static func valid(bits):
	if not bits is Array or bits.size()!=9:return false
	for n in bits:
		if not n is int or n<0 or n>3:return false
	return true

static func site(index):
	var i=index/3
	return TIPS[i].lerp(TIPS[(i+1)%3],SPANS[index%3])

static func edge(code):
	var points=PackedVector2Array()
	for side in 3:
		points.append(TIPS[side])
		for k in 3:
			var value=code[side*3+k]
			if not value:continue
			var mid=SPANS[k]
			var depth=(.212 if k==1 else .105)*(.739 if value==1 else 1.)
			var half=.142 if k==1 else .091
			# Moving toward the opposite vertex instead of offsetting by a
			# fixed pixel count keeps adjacent cuts disjoint at a folded tip.
			for pair in PROFILE[value]:
				var edge_point=TIPS[side].lerp(TIPS[(side+1)%3],mid+half*pair[0])
				points.append(edge_point.lerp(TIPS[(side+2)%3],pair[1]*depth))
	return points

static func repeat(points,part):
	var result=PackedVector2Array()
	for p in points:
		var q=p if part%2==0 else Vector2(p.y,p.x)
		match part/2:
			0:result.append(q)
			1:result.append(Vector2(-q.y,q.x))
			2:result.append(-q)
			3:result.append(Vector2(q.y,-q.x))
	return result

static func flower(code,size,summer=false):
	var points=edge(code)
	var triangles=Geometry2D.triangulate_polygon(points)
	var verts=PackedVector3Array()
	var normals=PackedVector3Array()
	var colors=PackedColorArray()
	var indices=PackedInt32Array()
	for part in 8:
		var wedge=repeat(points,part)
		var offset=verts.size()
		for v in wedge:
			var mountain=minf(minf(absf(v.x),absf(v.y)),absf(absf(v.x)-absf(v.y))*.707)
			var ridge=.0003+mountain*.005
			verts.append(Vector3(v.x*size,-v.y*size,ridge))
			normals.append(Vector3(0.,.017 if part%2==0 else -.017,1.).normalized())
			var dye=Color("c33525") if not summer else Color("de8774").lerp(Color("c95b4b"),.5+v.y*.475)
			colors.append(dye.darkened(.043*(part%2)+.026*cos(v.x*9.+v.y)))
		for j in triangles.size()/3:
			for n in ([0,1,2] if part%2==0 else [0,2,1]):indices.append(offset+triangles[j*3+n])
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=verts
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_COLOR]=colors
	arrays[Mesh.ARRAY_INDEX]=indices
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

static func mount(parent,at,code,width=.452,summer=false):
	var paper=MeshInstance3D.new()
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.roughness=1.
	mat.metallic_specular=.0
	mat.emission_enabled=true
	mat.emission=Color("9d2818" if not summer else "682420")
	mat.emission_energy_multiplier=.329 if not summer else .21
	if summer:mat.albedo_color=Color("dbd9cc")
	paper.name="PaperInJuly" if summer else "CutOnNewYearsEve"
	paper.mesh=flower(code,width*.5,summer)
	paper.material_override=mat
	paper.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	paper.position=at
	# Inside / outside mirror. Rotate only around the viewing axis.
	paper.rotation.z=.026 if summer else -.026
	parent.add_child(paper)
	return paper

static func draw_ink(u,code,center,radius,ink,turn=.0):
	if not valid(code):return
	var v=edge(code)
	for i in 8:
		var out=PackedVector2Array()
		for p in repeat(v,i):out.append(center+p.rotated(turn)*radius)
		u.draw_colored_polygon(out,ink.darkened(.041*(i%2)))
