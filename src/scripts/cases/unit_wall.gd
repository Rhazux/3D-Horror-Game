extends Node3D
const R=preload("res://scripts/cases/recovery_scene.gd")
const Sheet=preload("res://scripts/cases/scene_manifest.gd")
const Pen=preload("res://scripts/cases/unit_ink.gd")
const Ink=Color("#301b12")
const Red=Color("#7f211b")
const Pin=preload("res://assets/unit16/pin.glb")
const Mono=preload("res://assets/fonts/texgyrecursor-bold.otf")
const Note=preload("res://assets/fonts/CrimsonText-Italic.ttf")
var ink:Pen
var wall:Node3D
var papers:Node3D
var dry:Node3D
var content:Array=[]
var index:=0
var pins:Array[Transform3D]=[]
var ctx:Dictionary={}
var active:=""
var tools:Control
var owner_room
var view:SubViewport
var thread:=StandardMaterial3D.new()
var grabbing:=false

static func snapshot(f) -> Dictionary:
	var h:Dictionary={"victim":f.c.get("victim",{}).get("gender",""),"site":f.c.get("pavilion","prijem"),"date":f.c.get("date",""),"items":[],"photos":[],"run_id":f.run_id,"code":f.c.code,"people":[],"links":[]}
	for e:Dictionary in f.display_evidence():
		h.items.append(str(e.title))
		h.get_or_add("labels",{})[e.id]=str(e.title)
	for pid:String in f.heard:
		var person:Dictionary=f.person(pid)
		if person.is_empty():continue
		h.people.append({"name":person.name,"gender":person.gender,"quote":f.EvidenceText.statement(f.c,person,person.statement[0]).left(97)})
		if h.people.size()==2:break
	for link:Dictionary in f.links:
		if f.has(link.a) and f.has(link.b):h.links.append(f.display_ev(link.a).title+" / "+f.display_ev(link.b).title)
	return h

func build(attempts:Array) -> void:
	thread.albedo_color=Color("#bc271a")
	thread.roughness=.91
	wall=Geo.node(self,Vector3(2.73,2.184,4.127),180)
	dry=Geo.node(self,Vector3(-.2,2.036,4.127),180)
	R.prop(wall,"caseboard",Vector3.ZERO)
	R.prop(dry,"dryboard",Vector3.ZERO)
	image(wall,preload("res://assets/ui/pressed_cork.webp"),Vector2(2.91,1.53),Vector3.ZERO)
	view=SubViewport.new()
	view.size=Vector2i(1830,1180)
	view.disable_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(view)
	ink=Pen.new()
	ink.size=view.size
	view.add_child(ink)
	image(dry,view.get_texture(),Vector2(1.83,1.18),Vector3.ZERO,true)
	for a:Dictionary in attempts:
		if a.get("status")=="uzavřený":content.append(a)
	refresh()

const Faces=preload("res://assets/unit16/directory.png")
const People=preload("res://scripts/cases/nc_data_v3.gd").PEOPLE

func portrait(person:Dictionary)->Texture2D:
	var i:=People.find_custom(func(card):return card.name==person.name)
	if i<0:i=(10 if person.gender=="f" else 0)+absi(String(person.name).hash())%10
	var tile:=AtlasTexture.new()
	tile.atlas=Faces
	var span:=Faces.get_size()/Vector2(5,4)
	tile.region=Rect2(span*Vector2(i%5,i/5)+Vector2(7,5),span-Vector2(14,10))
	return tile

func image(n:Node3D,tex:Texture2D,span:Vector2,at:Vector3,matte:=false) -> void:
	var q:=QuadMesh.new()
	q.size=span
	var mat:=StandardMaterial3D.new()
	if tex is AtlasTexture:
		mat.albedo_texture=tex.atlas
		var sz:Vector2=tex.atlas.get_size()
		var ratio:Vector2=tex.region.size/sz
		var offset:Vector2=tex.region.position/sz
		mat.uv1_scale=Vector3(ratio.x,ratio.y,1.)
		mat.uv1_offset=Vector3(offset.x,offset.y,0.)
	else:mat.albedo_texture=tex
	mat.roughness=.76
	if matte:
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color=Color("#cdd0bb")
	q.material=mat
	var item:=MeshInstance3D.new()
	item.mesh=q
	item.position=at
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(item)

func slip(x:float,y:float,w:float,h:float,tilt:float,title:String,tint:Color,tex:Texture2D=null,memo:=false) -> Vector3:
	var z:=.005+.001*(pins.size()%5)
	var n:=Geo.node(papers,Vector3(x,y,z))
	n.rotation.z=deg_to_rad(tilt)
	Geo.box(n,Vector3(w,h,.002),Vector3.ZERO,Mats.solid(tint,.88),Vector3.ZERO,false)
	var pos:=Vector3(0,0,.002)
	if tex:
		image(n,tex,Vector2(w-.028,h-.082),Vector3(0,.022,.002))
		pos.y=-h*.5+.027
	elif not memo:
		for i in 4:
			Geo.box(n,Vector3(w*(.65+i*.04),.0014,.0005),Vector3(0,-h*(.25+i*.045),.0013),Mats.solid(Color("#987e5d")),Vector3.ZERO,false)
		pos.y=h*.08
	# Lifted corner and bent clip.
	if pins.size()%2==0:
		Geo.box(n,Vector3(.048,.016,.001),Vector3(w*.5-.024,-h*.5+.009,.003),Mats.sheet(),Vector3(-15,0,0),false)
		Geo.box(n,Vector3(.008,.061,.003),Vector3(-w*.37,h*.5-.022,.003),Mats.chrome(),Vector3.ZERO,false)
	var label:=Geo.label(n,title,pos,Vector3.ZERO,36,.00103 if memo else .00083,Red if memo else Ink)
	label.shaded=true
	label.font=Note if memo else Mono
	label.width=(w-.03)/label.pixel_size
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.outline_size=0
	var p:=n.transform*Vector3(0,h*.5-.024,.001)
	pins.append(Transform3D(Basis.IDENTITY,p))
	return p+Vector3.BACK*.024

# Side pins route related sources through the margins, away from copy.
func tie(a:Vector3,b:Vector3) -> void:
	if absf(a.y-b.y)>.112:
		var margin:float=-.64 if minf(a.x,b.x)<-.64 else (.855 if maxf(a.x,b.x)>.864 else (.218 if b.x>0 else -.518))
		var via:=Vector3(margin,a.y,.033)
		var lower:=Vector3(via.x,b.y,.034)
		for point in [via,lower]:pins.append(Transform3D(Basis.IDENTITY,point-Vector3.BACK*.024))
		strand(a,via)
		strand(via,lower)
		strand(lower,b)
	else:strand(a,b)

func strand(a:Vector3,b:Vector3) -> void:
	if a.distance_squared_to(b)<.00001:return
	var mesh:=CylinderMesh.new()
	mesh.top_radius=.0031
	mesh.bottom_radius=.0031
	mesh.height=a.distance_to(b)
	mesh.radial_segments=6
	mesh.rings=0
	mesh.material=thread
	var wire:=MeshInstance3D.new()
	wire.mesh=mesh
	wire.quaternion=Quaternion(Vector3.UP,a.direction_to(b))
	wire.position=(a+b)*.5
	papers.add_child(wire)

func refresh() -> void:
	if papers:
		wall.remove_child(papers)
		papers.queue_free()
	papers=Geo.node(wall)
	pins.clear()
	ctx=content[index] if content.size() else {"code":"TRAINING   /   47-A","pav_name":"St. Anne’s Hospital","victim_name":"Practice file","board":{"site":"prijem","items":["Visitors’ book","Night shift ledger","Telephone slip","Entrance photographs"],"date":"Training file","people":[{"name":"Training witness","gender":"f","quote":"I left before the desk clock stopped."},{"name":"Practice visitor","gender":"m","quote":"The porter unlocked the side door just before I arrived."}],"links":["Night shift ledger / Visitors’ book"]}}
	var data:Dictionary=ctx.get("board",{})
	var items:Array=data.get("items",[])
	var witnesses:Array=data.get("people",[])
	var site:String=data.get("site","")
	var texture:Texture2D
	if site in ["prijem","provoz","zasobovani","hudba"]:texture=load("res://assets/ui/pavilon_"+site+".jpg")
	# Back copies, cross streets and the file jacket sit behind the active records.
	var map_card:=Geo.node(papers,Vector3(-.066,.087,.0018))
	map_card.rotation.z=-.048
	image(map_card,preload("res://assets/unit16/district.jpg"),Vector2(1.104,.815),Vector3.ZERO)
	for i in 7:
		var paper:=Geo.node(papers,Vector3([-1.023,-.94,.452,.995,-.138,.996,-.996][i],[.441,-.46,.09,.38,.542,-.182,-.104][i],.0023+i*.00028))
		paper.rotation.z=deg_to_rad([9,-11,6,9,4,-8,12][i])
		Geo.box(paper,Vector3(.504,.343,.00024),Vector3.ZERO,Mats.solid(Color("#cab488") if i%2 else Color("#af9360"),.88),Vector3.ZERO,false)
		var copy:=Geo.label(paper,"COUNTY GAZETTE   /   LOCAL NEWS" if i%2 else "COLD CASES     /     RECORDS UNIT",Vector3(0,.135,.0004),Vector3.ZERO,19,.0009,Ink)
		copy.font=Mono
		copy.outline_size=0
		copy.shaded=true
	var p:=slip(-1.03,.473,.68,.39,3,ctx.get("pav_name",""),Color("#ebdebb"),texture)
	var top:=slip(-.19,.517,.82,.29,-2,ctx.code+"\n"+ctx.get("victim_name","")+"\n"+data.get("date",""),Color("#dfc294"))
	tie(p,top)
	var ledger:=Career.load_profile()
	var seal:Dictionary=ledger.get("closures",{}).get(Career._code(ctx.code),{})
	var approved:bool=not seal.is_empty() and seal.get("run_id","")==ctx.get("run_id","")
	var label:="TRAINING ONLY" if content.is_empty() else ("CERTIFIED" if approved else "FILED   /   REVIEW")
	if approved:
		var address:=preload("res://scripts/cases/case_letters.gd").catalogue(ledger,content)
		for card:Dictionary in address.cards:
			if card.file.run_id!=ctx.run_id or card.id=="":continue
			var story:Array=preload("res://scripts/cases/case_letters.gd").NOTES[card.id]
			var done:bool=ledger.get("letters",{}).get(card.id,{}).get("done",false)
			slip(.76,-.55,.61,.219,-3,("SOUVENIR   /   "+story[8]) if done else ("SEALED   /   "+story[0]),Color("#f5d490"),null,true)
	tie(top,slip(.527,.56,.399,.194,4,label,Color("#e2b365"),null,true))
	var focus:=slip(-.13,.052,.59,.429,2,"RECOVERY LOG\n"+("\n".join(items.slice(0,4)) if items.size() else "See archive"),Color("#e8d3ad"))
	var left_pin:=Vector3(-.451,.27,.03)
	pins.append(Transform3D(Basis.IDENTITY,left_pin-Vector3.BACK*.024))
	strand(top,Vector3(-.63,top.y,.033))
	strand(Vector3(-.63,top.y,.033),Vector3(-.63,left_pin.y,.033))
	strand(Vector3(-.63,left_pin.y,.033),left_pin)
	strand(left_pin,focus)
	for i in mini(2,witnesses.size()):
		var who:Dictionary=witnesses[i]
		var pic:Texture2D=portrait(who)
		var anchor:=slip(1.094,.43-i*.52,.338,.432,-4+i*8,who.name,Color("#f4e3bf"),pic)
		if i==0:tie(anchor,Vector3(.723,.634,.03))
		tie(anchor,slip(.562,.232-i*.443,.53,.322,3-i*5,who.quote,Color("#e6d6ad"),null,true))
	for i in mini(3,items.size()):
		var note:String=items[i]
		var anchor:=slip(-1.04,.098-i*.296,.627,.207,-4+i*3,note,Color("#d6bd89"))
		if i==0:tie(anchor,focus)
	if content.is_empty():
		slip(-1.043,-.614,.476,.123,-3,"Who had the keys?",Color("#ead28b"),null,true)
	var field:Texture2D
	var print_id:String=ledger.get("mounts",{}).get(ctx.get("run_id",""),"")
	var prints:Array=ctx.get("field_photos",[]) if print_id!="" else data.get("photos",[])
	for shot:Dictionary in prints:
		if print_id!="" and (shot.get("format")!=1 or shot.get("file")!=print_id or shot.get("code")!=ctx.code):continue
		if shot.has("format") and (shot.get("profile","")!=ledger.get("photo_key","-") or shot.get("run","")!=ctx.get("run_id","")):continue
		var path:=Sheet.photo_path(shot.get("file",""))
		if path!="" and FileAccess.file_exists(path):
			var img:=Image.load_from_file(path)
			if img:
				img.resize(720,405)
				field=ImageTexture.create_from_image(img)
				break
	if field:tie(focus,slip(-.184,-.465,.61,.388,-3,"FIELD CAMERA",Color("#eee2c9"),field))
	else:tie(focus,slip(-.184,-.465,.55,.278,-3,"Check the source.\nWhich clock?\nWhich entrance?",Color("#edc872"),null,true))
	if not field and content.is_empty():
		slip(.996,-.515,.297,.245,-6,"47-A  /  MAP",Color("#dec9ab"),preload("res://assets/unit16/district.jpg"))
	var work:Array=data.get("links",[])
	if work.size():tie(focus,slip(.561,-.537,.61,.245,4,"HYPOTHESIS\n"+str(work[0]).left(76),Color("#edc872"),null,true))
	if witnesses.is_empty() and data.get("victim","")!="":
		var victim:Texture2D=portrait({"gender":data.victim,"name":ctx.victim_name})
		tie(top,slip(1.027,.426,.407,.438,3,ctx.victim_name,Color("#efe0c2"),victim))
		tie(focus,slip(.55,.114,.52,.436,-3,"FILE INVENTORY\n"+str(ctx.get("found",0))+" exhibits\n"+str(ctx.result.get("ok",0))+" / "+str(ctx.result.get("of",0))+" findings supported",Color("#dec9ab")))
	if witnesses.size()<2:
		tie(focus,slip(1.047,-.134,.413,.363,-3,"District 04",Color("#dec9ab"),preload("res://assets/unit16/district.jpg")))
	if not work.size():
		tie(top,slip(.556,-.522,.537,.235,2,"Review the signed report in Case Archive.",Color("#e4c890"),null,true))
	var unit:=Pin.instantiate()
	var model:MeshInstance3D=unit.find_children("*","MeshInstance3D",true,false)[0]
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=model.mesh
	batch.instance_count=pins.size()
	for i in pins.size():batch.set_instance_transform(i,pins[i])
	var dots:=MultiMeshInstance3D.new()
	dots.multimesh=batch
	papers.add_child(dots)
	unit.free()
	ink.choose(str(ctx.get("run_id","")) if ctx.get("run_id","")!="" else ctx.code+"-"+str(ctx.get("attempt_no",0)),str(ctx.code))


var selectors:OptionButton
var input:LineEdit
var last_point:=Vector2.ZERO

func action(row:Container,title:String,job:Callable) -> Button:
	var b:=Button.new()
	b.text="  "+title+"  "
	for style in ["normal","hover","pressed"]:
		var panel:=StyleBoxFlat.new()
		panel.bg_color=Color("#384644") if style=="normal" else Color("#845532")
		panel.set_corner_radius_all(3)
		panel.set_content_margin_all(4)
		panel.border_width_bottom=2
		panel.border_color=Color("#bf9860")
		b.add_theme_stylebox_override(style,panel)
	b.add_theme_color_override("font_color",Color("#fff0cf"))
	b.pressed.connect(job)
	row.add_child(b)
	b.focus_mode=Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size",19)
	return b

func bar(top:bool) -> HBoxContainer:
	var b:=PanelContainer.new()
	tools.add_child(b)
	b.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP if top else Control.PRESET_CENTER_BOTTOM)
	b.grow_horizontal=Control.GROW_DIRECTION_BOTH
	b.grow_vertical=Control.GROW_DIRECTION_END if top else Control.GROW_DIRECTION_BEGIN
	var bg:=StyleBoxFlat.new()
	bg.bg_color=Color("#151e21f5")
	bg.set_content_margin_all(9)
	b.add_theme_stylebox_override("panel",bg)
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",8)
	b.add_child(row)
	return row

func show_board(room,side:String) -> Control:
	owner_room=room
	active=side
	grabbing=false
	tools=Control.new()
	room.hud.add_child(tools)
	tools.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tools.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var row:=bar(true)
	action(row,"Evidence wall",room.switch_station.bind("wall"))
	action(row,"Whiteboard",room.switch_station.bind("dry"))
	var list:=OptionButton.new()
	row.add_child(list)
	if content.is_empty():list.add_item("47-A   /   Training only")
	for a:Dictionary in content:list.add_item(a.code+"   ·   "+a.get("victim_name",""))
	list.select(index)
	list.item_selected.connect(change)
	action(row,"Back   [Esc]",room.close_page)
	if side=="dry":
		ink.state=Label.new()
		row.add_child(ink.state)
		ink.dirty()
		var bottom:=bar(false)
		for mode:String in ["Pen","Line","Arrow","Circle","Erase"]:
			action(bottom,mode,func():ink.tool=mode;ink.pending="";ink.dirty())
		action(bottom,"Undo",ink.undo)
		for i in 4:
			var dot:=action(bottom,"●",func():ink.colour=i;ink.dirty())
			dot.add_theme_color_override("font_color",ink.COLORS[i].lightened(.36))
		input=LineEdit.new()
		input.custom_minimum_size.x=238
		input.placeholder_text="Write a note, then Enter"
		input.max_length=72
		bottom.add_child(input)
		input.text_submitted.connect(place)
		action(bottom,"Place text",func():place(input.text))
		selectors=OptionButton.new()
		selectors.fit_to_longest_item=false
		selectors.custom_minimum_size.x=190
		bottom.add_child(selectors)
		options()
		selectors.item_selected.connect(func(i:int):
			if i>0:place(selectors.get_item_text(i))
			selectors.select(0))
	else:
		var info:=Label.new()
		info.text="Closed files   /   String marks working connections. Review the verdict in the archive."
		var tray:=bar(false)
		action(tray,"Cards & letters",_letters).focus_mode=Control.FOCUS_ALL
		info.text="Filed attempts   /   Only complete cases receive a card."
		tray.add_child(info)
	var cam:Camera3D=room.camera
	if not cam.current:cam.global_transform=room.player.cam.global_transform
	cam.make_current()
	var anchor:Node3D=dry if side=="dry" else wall
	var aspect:float=room.get_viewport().get_visible_rect().size.aspect()
	var depth:=maxf(1.59,3.04/aspect) if side=="wall" else maxf(1.28,1.94/aspect)
	var end:=anchor.global_transform*Transform3D(Basis.IDENTITY,Vector3(0,0,depth*1.32))
	var move:=create_tween().set_parallel().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	room.travel=move
	move.tween_property(cam,"global_transform",end,.41)
	move.tween_property(cam,"fov",50.,.41)
	return tools

func place(value:String) -> void:
	ink.pending=value.strip_edges()
	input.clear()
	input.release_focus()
	ink.dirty()

func change(i:int) -> void:
	index=i
	refresh()
	if active=="dry":options()

func options() -> void:
	selectors.clear()
	selectors.add_item("Pin from file…")
	selectors.add_item(ctx.get("victim_name",""))
	selectors.add_item(ctx.get("pav_name",""))
	for title:String in ctx.get("board",{}).get("items",[]):selectors.add_item(title)

func _letters()->void:
	if tools.has_node("Envelopes"):return
	var sleeve:=preload("res://scripts/cases/case_letters.gd").new()
	sleeve.name="Envelopes"
	tools.add_child(sleeve)
	sleeve.start(content,refresh,ctx.get("run_id",""))

func touch(event:InputEvent) -> bool:
	if is_instance_valid(tools) and tools.has_node("Envelopes"):
		if event.is_action_pressed("ui_cancel"):
			tools.get_node("Envelopes").queue_free()
			return true
		return false
	if event.is_action_pressed("ui_cancel"):
		owner_room.close_page()
		return true
	if active!="dry" or not event is InputEventMouse:return false
	var motion:=event is InputEventMouseMotion
	if motion and not grabbing:return false
	if not motion and (not event is InputEventMouseButton or event.button_index!=MOUSE_BUTTON_LEFT):return false
	var cam:Camera3D=owner_room.camera
	var ray:=cam.project_ray_normal(event.position)
	var hit=Plane(dry.global_basis.z,dry.global_position).intersects_ray(cam.project_ray_origin(event.position),ray)
	if hit==null:return false
	var local:=dry.to_local(hit)
	var uv:=Vector2(local.x,-local.y)*1000.+ink.size*.5
	if not grabbing and (not Rect2(Vector2.ZERO,ink.size).has_point(uv) or owner_room.get_viewport().gui_get_hovered_control()!=null):return false
	if not motion:grabbing=event.pressed
	ink.handle(uv,grabbing,motion)
	return true
