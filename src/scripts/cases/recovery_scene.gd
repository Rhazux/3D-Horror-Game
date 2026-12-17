extends RefCounted
## Once per dispatch. Visual RNG is independent from scenario RNG.
const Dir = "res://assets/unit16/"
const Evidence = preload("res://scripts/cases/case_evidence.gd")
const Sheet = preload("res://scripts/cases/scene_manifest.gd")
const Tent = preload("res://assets/unit16/tent.glb")
const Scale = preload("res://assets/unit16/scales.png")

static func prop(parent: Node3D, key:String, position:Vector3, yaw:float=0.) -> Node3D:
	var asset := load(Dir+key+".glb") as PackedScene
	var item := asset.instantiate() as Node3D
	item.position = position
	item.rotation.y = yaw
	parent.add_child(item)
	return item

static func marker(parent:Node3D, number:int, at:Vector3, yaw:float, id:String) -> void:
	var tent := Tent.instantiate() as Node3D
	tent.name="Exhibit%02d"%number
	tent.set_meta("record",id)
	parent.add_child(tent)
	tent.position=at
	tent.rotation.y=yaw
	for model: MeshInstance3D in tent.find_children("*","MeshInstance3D",true,false):
		for i in model.mesh.get_surface_count():
			var base := model.mesh.surface_get_material(i) as StandardMaterial3D
			if not base or not base.resource_name.begins_with("Number plate"):continue
			var mat := base.duplicate() as StandardMaterial3D
			mat.albedo_texture = Scale
			mat.albedo_color=Color("#b0843f")
			mat.metallic_specular=.13
			mat.roughness=.66
			mat.uv1_offset = Vector3((number-1)%4,(number-1)/4,0)*.25
			mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			model.set_surface_override_material(i,mat)
			tent.set_meta("printed",true)

static func vacant(level,role:String,at:Vector3,half:float,avoid:Array,strict:=true) -> bool:
	var point := Vector2(at.x,at.z)
	var rect := Rect2(point-Vector2.ONE*half,Vector2.ONE*half*2)
	if not level.room_rects[role].grow(-.09).encloses(rect):return false
	for box:Rect2 in level._blocked[role]:
		if box.intersects(rect):return false
	if strict:
		for box:Rect2 in level._access[role]:
			if box.intersects(rect):return false
	for d:Vector3 in level.room_doors[role]:
		if d.distance_to(at)<1.17+half:return false
	for old:Rect2 in avoid:
		if rect.intersects(old):return false
	return true

# A free point is insufficient: for a new floor sample reserve sight and
# elbow clearance from two distinct approaches. Old layouts use their own rule.
static func reachable(level,role:String,spot:Vector3) -> bool:
	var start:=Vector2(spot.x,spot.z)
	var inside:Rect2=level.room_rects[role].grow(-.36)
	var first:=-1
	for i in 12:
		var step:=Vector2.RIGHT.rotated(PI*i/6.)
		var target:=start+.79*step
		if not inside.has_point(target):continue
		var ok:=true
		for box:Rect2 in level._blocked[role]:
			if box.grow(.36).has_point(target) or box.grow(.16).has_point(start+step*.24) or box.grow(.21).has_point(start+step*.49):
				ok=false
				break
		if ok:
			if first<0:first=i
			elif i-first>=2 and i-first<=10:return true
	return false

static func nearest(level,role:String,base:Vector3,avoid:Array,half:float,offset:float,check_stance:=false) -> Vector3:
	for ring in 17:
		for j in 20:
			var spot:=base+Vector3.RIGHT.rotated(Vector3.UP,offset+j*PI*.1)*(.28+ring*.13)
			if vacant(level,role,spot,half,avoid,ring<9) and (not check_stance or reachable(level,role,spot)):return spot
	return Vector3.INF

# New N9 visits only. All candidates use the finished room's real obstructions.
# The scene seed is independent of case generation, answers and tool selection.
static func _beside(level,role:String,near:Vector3,avoid:Array,half:float,seed_value:int,used:Array,follow:=false) -> Vector3:
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value
	var bounds:Rect2=level.room_rects[role]
	var best:=Vector3.INF
	var highest:=-INF
	var points:Array[Vector3]=[]
	# Follow the open edges of fittings instead of drawing a second row of desks.
	for box:Rect2 in level._blocked[role]:
		if box.get_area()<.21 or box.size.length()>4.5:continue
		if not bounds.has_point(box.get_center()):continue
		for i in 4:
			var normal:=Vector2.RIGHT.rotated(PI*.5*i)
			var tangent:=normal.orthogonal()
			var p:=box.get_center()+normal*(.5*normal.abs().dot(box.size)+half+rng.randf_range(.046,.23))
			p+=tangent*rng.randf_range(-.41,.41)*tangent.abs().dot(box.size)
			points.append(Vector3(p.x,0,p.y))
	for spot in points:
		if not vacant(level,role,spot,half,avoid,false):continue
		var distance:=3.4
		for old:Vector3 in used:distance=minf(distance,old.distance_to(spot))
		var score:=minf(distance,2.1)*1.32-(.81 if follow else .21)*spot.distance_to(near)+rng.randf_range(-.34,.34)
		if distance<.82:score-=4.
		if score>highest and reachable(level,role,spot):
			highest=score
			best=spot
	if best!=Vector3.INF:return best
	# Tight layouts still need two usable approaches, even when the walls are full.
	for i in 56:
		var s:=Vector3(rng.randf_range(bounds.position.x,bounds.end.x),0,rng.randf_range(bounds.position.y,bounds.end.y))
		if vacant(level,role,s,half,avoid,false) and reachable(level,role,s):return s
	return Vector3.INF

static func _district(bounds:Rect2,spot:Vector3)->String:
	var at:=(Vector2(spot.x,spot.z)-bounds.position)/bounds.size
	var s:="north" if at.y<.35 else ("south" if at.y>.65 else "")
	s+="west" if at.x<.35 else ("east" if at.x>.65 else "")
	return "centre" if s.is_empty() else s

static func _loose(level,file,role:String,avoid:Array,used:Array) -> void:
	var desks:=[]
	for id:String in file.survey.marks:
		if file.survey.extra.has(id):continue
		var n:Node3D=level.evidence_nodes[id]
		var e:Dictionary=file.ev(id)
		var original:=n.position
		var foot:=Vector3(original.x,0,original.z)
		if original.y<.3:
			used.append(foot)
			continue
		var support:Node3D=level._spot_nodes.get(id)
		if not support:
			for pad:Dictionary in level._surfaces[role]:
				if pad.pos.distance_to(original)<.03:
					support=pad.node
					break
		var shared:bool=support!=null and desks.has(support)
		var portable:bool=e.kind=="print" or (e.kind=="trait" and e.get("trait","") in ["B","C","D"])
		var paperwork:bool=e.kind in ["photo","doc","overlay"] and not e.has("field_location") and not e.has("apparatus")
		var fall:bool=portable or (shared and paperwork)
		if fall:
			var salt:=Sheet.sequence(file.c,"fallen/"+id)
			var p:=_beside(level,role,foot,avoid,.255,salt,used)
			if p!=Vector3.INF:
				n.position=p+Vector3.UP*.001
				n.rotation.y=atan2(foot.x-p.x,foot.z-p.z)+deg_to_rad(float(salt%121)-60.)
				n.set_meta("displaced",true)
				avoid.append(Rect2(p.x-.255,p.z-.255,.51,.51))
				used.append(p)
				e.field_model="floor"
				e.field_sector=_district(level.room_rects[role],p)
				file._display_cache.erase(id)
				continue
		if support:desks.append(support)
		used.append(foot)

static func install(level,file) -> void:
	if file.survey.is_empty():return
	var survey:Dictionary=file.survey
	var role:String=survey.role
	var root:=Node3D.new()
	root.name="Discovery"
	level.add_child(root)
	var bounds:Rect2=level.room_rects[role]
	var mid:=Vector3(bounds.get_center().x,0,bounds.get_center().y)
	var doors:Array=level.room_doors[role]
	var entry:Vector3=doors.front() if doors.size() else mid
	var avoid: Array=[]
	for node:Node3D in level.evidence_nodes.values():
		if node.position.y<.3:avoid.append(Rect2(node.position.x-.26,node.position.z-.2,.52,.4))
	var scattered:bool=survey.edition>=4 and int(file.c.get("gen_version",0))==9
	var used:Array=[]
	if scattered:_loose(level,file,role,avoid,used)
	var points: Array=[]
	for d:Vector3 in doors:
		var dir:=d-mid
		var side:=Vector3(signf(dir.x),0,0) if absf(dir.x)/bounds.size.x>absf(dir.z)/bounds.size.y else Vector3(0,0,signf(dir.z))
		# Mount across the lintel above the moving slab, not over the latch.
		# The torn tails stay on the two outer jambs even at full extension.
		var pos:=Vector3(d.x,2.344,d.z)+side*.144
		if points.any(func(o):return o.distance_to(pos)<1.):continue
		points.append(pos)
		var web:=prop(root,"web"+str((int(survey.web)+points.size())%3),pos,atan2(side.x,side.z))
		web.scale=Vector3(1.13,1.,.51)
	var rng:=RandomNumberGenerator.new()
	rng.seed=survey.layout
	var axis:=rng.randf_range(0,TAU)
	var composition:=int(file.c.get("composition",-1))
	if composition>=0: axis=TAU*(float(composition)+rng.randf_range(-.42,.42))/12.
	var exhibits:Array=[]
	for id:String in survey.marks:
		if survey.extra.has(id):continue
		var n:Node3D=level.evidence_nodes[id]
		var floor_pos:=Vector3(n.position.x,0,n.position.z)
		var a:=nearest(level,role,floor_pos,avoid,.096,axis)
		if a==Vector3.INF:
			root.set_meta("unplaced_"+id,true)
			continue
		avoid.append(Rect2(a.x-.099,a.z-.099,.198,.198))
		exhibits.append([id,a])
	# Associate each addition with a distinct real furnishing or a patch
	# adjoining its footprint. Keep the centre walkable and the door arcs free.
	var patches:Array=[]
	for surface:Dictionary in level._surfaces[role]:
		if surface.get("site_reserved",false) or surface.free:patches.append(surface)
	var anchors:Array=[]
	for box:Rect2 in level._blocked[role]:
		if box.get_area()<.21 or box.size.length()>4.5:continue
		var inside:=box.get_center()
		if not bounds.has_point(inside):continue
		var normal:Vector2=(bounds.get_center()-inside).normalized()
		var edge:=inside+normal*(.42+.5*(absf(normal.x)*box.size.x+absf(normal.y)*box.size.y))
		anchors.append(Vector3(edge.x,0,edge.y))
	var zone:=mid
	if composition>=0 and anchors.size():
		var target:=mid+Vector3.RIGHT.rotated(Vector3.UP,axis)*minf(bounds.size.x,bounds.size.y)*.45
		anchors.sort_custom(func(a,b):return a.distance_squared_to(target)<b.distance_squared_to(target))
		zone=anchors.front()
	elif anchors.size():zone=anchors[rng.randi_range(0,anchors.size()-1)]
	else:zone+=Vector3.RIGHT.rotated(Vector3.UP,axis)*minf(bounds.size.x,bounds.size.y)*.21
	var site:=int(file.c.map)
	for id:String in survey.extra:
		var record:Dictionary=survey.extra[id].duplicate()
		var on_floor:=true
		var base:=Vector3.INF
		var yaw:=0.
		var sample:bool=record.kind=="sample"
		var support:="floor"
		var half:=.31 if sample else .157
		# A returned brass token may be left on a separate, bare work surface.
		# Never share a desk, put fibres in a neat row or move a dated stain.
		if scattered and id=="unit16_print" and Sheet.sequence(file.c,"token-rest")%3==0:
			for pad:Dictionary in patches:
				if not pad.get("site_reserved",false):continue
				var q:=Vector3(pad.pos.x,0,pad.pos.z)
				if used.any(func(old:Vector3):return old.distance_to(q)<1.12):continue
				base=pad.pos
				yaw=deg_to_rad(pad.rot)
				support=pad.model
				on_floor=false
				break
		if not scattered and not sample and not patches.is_empty() and id!="unit16_B":
			var anchor:Dictionary=patches.pop_at(rng.randi_range(0,patches.size()-1))
			base=anchor.pos
			yaw=deg_to_rad(anchor.rot)
			support=anchor.model
			on_floor=false
		if on_floor:
			var start:Vector3=zone if sample else (anchors[rng.randi_range(0,anchors.size()-1)] if anchors.size() else zone)
			var reserve:bool=survey.edition>=3
			if record.get("watch_packet",false):
				var w:Dictionary=file.c.night.watch
				var graph:=preload("res://scripts/cases/night_travel.gd").new(file.c)
				var door:Vector2=graph.portals[w.origin].filter(func(d):return d.next==w.post)[0].at
				var threshold:=Vector3(door.x,0,door.y)
				var at:Vector3=threshold.lerp(mid,[.23,.56,.78,.4][int(w.move)])
				start=at
			if scattered:base=_beside(level,role,start,avoid,half,Sheet.sequence(file.c,"loose/"+id),used,record.get("watch_packet",false))
			if base==Vector3.INF:base=nearest(level,role,start,avoid,half,axis,reserve)
			if base==Vector3.INF:base=nearest(level,role,mid,avoid,half,axis+.9,reserve)
			if reserve and not scattered and base==Vector3.INF:
				base=nearest(level,role,start,avoid,half,axis)
				if base==Vector3.INF:base=nearest(level,role,mid,avoid,half,axis+.9)
			if base==Vector3.INF:
				root.set_meta("unplaced_"+id,true)
				continue
			yaw=atan2(entry.x-base.x,entry.z-base.z)+rng.randf_range(-.74,.74)
			avoid.append(Rect2(base.x-half,base.z-half,half*2.,half*2.))
		if scattered:used.append(Vector3(base.x,0,base.z))
		var floor_pos:=Vector3(base.x,0,base.z)
		var flag:=Vector3.INF
		if on_floor:
			flag=nearest(level,role,floor_pos,avoid,.096,axis+.4)
		else:
			# One measured clear patch. Keep the scale on the same piece of
			# furniture as its trace, outside the trace's pick collider.
			var along:=Vector3.BACK.rotated(Vector3.UP,yaw)
			if along.dot(entry-base)<0.:along=-along
			flag=base-along*.086+along.cross(Vector3.UP)*.042
			base+=along*.064
		if flag==Vector3.INF:flag=nearest(level,role,mid,avoid,.093,axis)
		if flag==Vector3.INF:
			root.set_meta("unplaced_"+id,true)
			continue
		avoid.append(Rect2(flag.x-.098,flag.z-.098,.196,.196))
		if sample:
			zone=base
			support=level._floor_surface(role) if site!=0 else "tile"
		var object:=Evidence.new()
		record.plate=survey.marks[id]
		record.variant=Sheet.sequence(file.c,"surface/"+id)
		record.site=site
		record.support=support
		if record.get("source_edition",1)>=2:
			record.spot_label=support.replace("_"," ")+" · "+str(file.c.room_names[role])
			if scattered:
				record.spot_label+=" · "+_district(bounds,base)
				file._display_cache.erase(id)
			survey.extra[id].spot_label=record.spot_label
		object.configure(record)
		object.position=base
		object.rotation.y=yaw
		if scattered and not on_floor:
			object.rotation.y+=deg_to_rad(float(Sheet.sequence(file.c,"rim")%27)-13.)
		level.add_child(object)
		level.evidence_nodes[id]=object
		exhibits.append([id,flag])
		axis+=rng.randf_range(1.7,3.8)
	for pair:Array in exhibits:
		var spot:Vector3=pair[1]
		marker(root,int(survey.marks[pair[0]]),spot,atan2(entry.x-spot.x,entry.z-spot.z)+rng.randf_range(-.38,.38),pair[0])
	var theme:=nearest(level,role,zone,avoid,.192,axis)
	if theme!=Vector3.INF:
		if composition>=0 and (file.c.trail in ["receipt","relay"] or composition%3==2):
			preload("res://scripts/cases/workshop.gd").attach(root,"prop"+str(site),theme,axis)
		else:prop(root,"context"+str(site),theme,axis)
		avoid.append(Rect2(theme.x-.2,theme.z-.2,.4,.4))
	var detail:=nearest(level,role,zone,avoid,.229,axis+.7)
	if detail!=Vector3.INF and (composition<0 or composition%3!=0):prop(root,"remnant"+str(site),detail,axis-1.6)
	if file.c.pavilion=="provoz":
		_screening_room(level,root)
	root.set_meta("doors",points.size())
	root.set_meta("count",exhibits.size())

# The small staff auditorium is distinct from the public cinema.
# Test the remaining wall span after generating all furniture, apertures and records.
static func _screening_room(level,root:Node3D) -> void:
	if not level.room_rects.has("X"):return
	var room:Rect2=level.room_rects.X
	for side:Vector2 in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
		for t:float in [.5,.32,.68]:
			var p:=room.get_center()+room.size*side*.5-side*.21+side.orthogonal()*room.size*(t-.5)
			var ext:=side.abs()*.102+side.orthogonal().abs()*.918
			var rect:=Rect2(p-ext,ext*2.)
			if not room.encloses(rect) or not level._free_wall("X",rect) or level._window_hit("X",rect,2.52):continue
			if level.room_doors.X.any(func(d:Vector3):return Vector2(d.x,d.z).distance_to(p)<1.86):continue
			var frame:=Geo.node(root,Vector3(p.x,1.98,p.y),rad_to_deg(atan2(-side.x,-side.y)))
			Geo.box(frame,Vector3(1.71,.977,.036),Vector3.ZERO,Mats.rubber())
			Geo.box(frame,Vector3(1.643,.914,.005),Vector3.BACK*.022,Mats.solid(Color("#cec9b5"),.92))
			for y in [-.504,.504]:Geo.cyl(frame,.028,1.78,Vector3(0,y,0),Mats.dark_metal(),Vector3(0,0,90))
			Geo.sign_plate(frame,"STAFF SCREENING",Vector3(0,.633,.015),0,.76,.101)
			return
