extends StaticBody3D
## Fyzická stopa samostatného případu. Interakční objem a model sdílejí počátek.
## Co se stane po použití, rozhoduje řadič vyšetřování (signál `used`).

signal used(id: String)

const PRINTS := "res://assets/investigation/"

var data: Dictionary
var evidence_id := ""
var kind := ""
var ticket: Label3D
var collected := false:
	set(value):
		collected = value
		if is_instance_valid(ticket):
			ticket.text = str(data.get("plate","◆")) + ("  FILED" if value else "  RECORD")
			ticket.modulate = Color("#344039") if value else Color("#761e15")
var _busy := false
var receiver:Node3D
var sleeve:Node3D
var impression:Node3D


func configure(e: Dictionary) -> void:
	data = e
	evidence_id = e["id"]
	kind = e["kind"]
	name = "Stopa_" + evidence_id
	collision_layer = 2
	collision_mask = 0


func _ready() -> void:
	if data.has("experiment") and data.apparatus=="light":
		_test_unit()
		return
	if data.has("fit_test"):
		_case_model()
		return
	match kind:
		"terminal":
			# Keep the layout reservation and evidence ID for deterministic older files.
			collision_layer = 0
		"phone":
			# nástěnný služební telefon se seznamem linek
			Geo.box(self, Vector3(0.2, 0.28, 0.08), Vector3(0, 0, 0.04), Mats.solid(Color(0.52, 0.5, 0.42), 0.5))
			receiver=preload("res://assets/models/field_equipment/handset.glb").instantiate()
			add_child(receiver)
			receiver.position=Vector3(-.06,.0,.109)
			Geo.box(self,Vector3(.034,.009,.025),Vector3(-.06,.055,.093),Mats.chrome(),Vector3.ZERO,false)
			Geo.cyl(self, 0.035, 0.012, Vector3(0.04, 0.02, 0.085), Mats.chrome(), Vector3(90, 0, 0), 12)
			Geo.box(self, Vector3(0.32, 0.2, 0.004), Vector3(0, 0.3, 0.003), Mats.sheet())
			Geo.label(self, tr("sign.phone"), Vector3(0, 0.3, 0.007), Vector3.ZERO, 32, 0.0011, Color(0.15, 0.15, 0.15))
			_hit(Vector3(0.36, 0.6, 0.2), Vector3(0, 0.12, 0.08))
		"tape":
			Props.spawn(self, "case_recorder", Vector3.ZERO, 0, false)
			_hit(Vector3(0.3, 0.12, 0.22), Vector3(0, 0.05, 0))
		"sample":
			preload("res://scripts/cases/stain_16.gd").stain(self,int(data.get("variant",0)),int(data.get("site",0)),data.get("support","floor"),data.get("supplement",false) and data.get("source_edition",1)==1)
			_hit(Vector3(.29,.09,.19),Vector3(0,.035,0))
		"seat":
			Geo.label(self, tr("interact.seat_sign"), Vector3(0, 0.95, 0), Vector3(0, 0, 0), 40, 0.0014, Color(0.95, 0.8, 0.3)).billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
			_hit(Vector3(0.6, 1.0, 0.6), Vector3(0, 0.5, 0))
		"photo":
			var card := Geo.node(self)
			Geo.box(card, Vector3(0.16, 0.003, 0.115), Vector3(0, 0.0015, 0), Mats.solid(Color(0.92, 0.9, 0.84), 0.6))
			Geo.box(card, Vector3(0.14, 0.002, 0.09), Vector3(0, 0.0035, -0.004), Mats.solid(Color(0.18, 0.19, 0.18), 0.35))
			Geo.box(card, Vector3(0.06, 0.0015, 0.035), Vector3(0.025, 0.0048, 0.004), Mats.solid(Color(0.42, 0.42, 0.4), 0.4))
			_hit(Vector3(0.26, 0.06, 0.2), Vector3(0, 0.02, 0))
		"print":
			if data.get("supplement",false):
				preload("res://scripts/cases/recovery_scene.gd").prop(self,"token",Vector3.ZERO)
				Geo.label(self,str(data.title).get_slice(" ",2),Vector3(0,.0265,.013),Vector3(-90,0,0),24,.00066,Color("#342a1e"))
				_hit(Vector3(.19,.07,.14),Vector3(0,.027,0))
				return
			# kovové pouzdro služebního klíče se štítkem otisku
			Geo.box(self, Vector3(0.11, 0.025, 0.06), Vector3(0, 0.0125, 0), Mats.chrome(), Vector3.ZERO, false)
			Geo.box(self, Vector3(0.05, 0.006, 0.018), Vector3(0.075, 0.006, 0), Mats.solid(Color(0.7, 0.6, 0.3), 0.4, 0.8), Vector3.ZERO, false)
			_hit(Vector3(0.3, 0.1, 0.22), Vector3(0, 0.03, 0))
		"trait":
			if data.get("supplement",false):
				if data.has("trace_model"):
					var fabric:=preload("res://scripts/cases/recovery_scene.gd").prop(self,"trace19_"+str(int(data.trace_model)),Vector3.ZERO)
					# Blender exports linear COLOR_0. The importer may leave the
					# base material white even when the colour stream is present.
					for part:MeshInstance3D in fabric.find_children("*","MeshInstance3D",true,false):
						var dye:=part.get_active_material(0).duplicate() as StandardMaterial3D
						dye.vertex_color_use_as_albedo=true
						dye.vertex_color_is_srgb=false
						dye.albedo_color=Color(.84,.84,.84)
						dye.roughness=.92
						dye.metallic=0.
						part.set_surface_override_material(0,dye)
					_hit(Vector3(.226,.055,.15),Vector3(0,.026,0))
					return
				preload("res://scripts/cases/recovery_scene.gd").prop(self,"thread" if data.control_tool=="C" else "fray",Vector3.ZERO)
				_hit(Vector3(.224,.051,.14),Vector3(0,.022,0))
				return
			_trait_model(String(data.get("control_tool",data.get("trait","A"))))
		"overlay":
			Geo.paper(self, Vector3(0, 0.002, 0), 0.0, "paper_a.png", 0.24)
			_hit(Vector3(0.3, 0.06, 0.34), Vector3(0, 0.02, 0))
		"doc" when data.has("counterfoil"):
			var site:=int(data.site)
			preload("res://scripts/cases/workshop.gd").attach(self,"slip"+str(site))
			var label:=Geo.label(self,str(data.counterfoil),Vector3(.01,.016,.072),Vector3(-90,0,0),45,.00071,Color("#241b15") if site in [0,2] else Color("#ffeece"))
			label.outline_size=0
			var memo:=Geo.label(self,"PROPERTY    /    RECOVERY\n"+str(data.front),Vector3(-.004,.0125,-.05),Vector3(-90,0,0),24,.00029,Color("#261e17"))
			memo.width=570
			memo.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
			memo.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			memo.outline_size=0
			_hit(Vector3(.28,.07,.34),Vector3(0,.03,0))
		_:
			Props.spawn(self, "case_folio", Vector3.ZERO, 0, false)
			var cover := Mats.solid(Color(0.21,0.24,0.23),0.97)
			Geo.box(self,Vector3(0.193,0.0012,0.101),Vector3(0,0.0128,0.045),cover,Vector3.ZERO,false)
			var t := Geo.label(self, String(data.get("title", "")).to_upper(), Vector3(0, 0.0142, 0.045), Vector3(-90, 0, 0), 28, 0.0006, Color(0.90,0.855,0.735))
			t.shaded = false
			t.width = 300
			t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			if data.get("seal",false):
				_mount_strip()
			elif kind == "doc" and not str(data.get("front", "")).is_empty():
				var slip := Mats.solid(Color("#b8ac92"), 0.985)
				Geo.box(self, Vector3(.195, .0007, .125), Vector3(0, .0135, -.077), slip, Vector3.ZERO, false)
				var excerpt := str(data.front).replace("\n", " ").strip_edges()
				if excerpt.length() > 235:
					excerpt = excerpt.left(232).rsplit(" ", true, 1)[0] + "…"
				var ink := Geo.label(self, excerpt, Vector3(0, .0142, -.077), Vector3(-90, 0, 0), 24, .00028, Color("#24221f"))
				ink.width = 609
				ink.outline_size=0
				ink.shaded=false
				ink.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				ink.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			_hit(Vector3(0.28, 0.07, 0.34), Vector3(0, 0.03, 0))


	if kind in ["doc", "photo", "overlay", "trait", "tape", "sample", "print"]:
		add_to_group("field_records")
		# Folded stock, not a billboard. Keep the short tab inside the pick volume.
		if data.get("supplement",false) or data.has("plate") or kind=="sample":return
		var xy := Vector2(.092, -.112)
		if kind == "photo": xy = Vector2(.062, -.05)
		if kind in ["trait", "tape", "print"]: xy = Vector2(.098, -.079)
		if kind == "sample": xy = Vector2(.202, -.076)
		var y := .017 if kind == "doc" else .0035
		var tab := Geo.node(self, Vector3(xy.x, y, xy.y))
		Geo.box(tab, Vector3(.119,.002,.052),Vector3.ZERO,Mats.solid(Color("#d7b677"),.9),Vector3.ZERO,false)
		Geo.box(tab, Vector3(.012,.0025,.052),Vector3(-.052,0,0),Mats.solid(Color("#762e22"),.82),Vector3.ZERO,false)
		ticket = Geo.label(tab,"",Vector3(.005,.0016,0),Vector3(-90,0,0),40,.00047)
		ticket.shaded = true
		ticket.outline_size = 0
		collected = collected

## Physical carrier of a characteristic (v3). Each looks like what the record says.
func _trait_model(code: String) -> void:
	var brass := Mats.solid(Color(0.55, 0.45, 0.25), 0.45, 0.8)
	var paper := Mats.solid(Color("#d9cfb5"), 0.95)
	match code:
		"A":   # lock plate with two parallel notches beside the keyhole
			Geo.box(self, Vector3(0.16, 0.012, 0.09), Vector3(0, 0.006, 0), brass)
			Geo.box(self, Vector3(0.018, 0.004, 0.03), Vector3(0, 0.013, 0), Mats.solid(Color(0.05, 0.05, 0.05), 0.6))
			for x in [-0.045, -0.036]:
				Geo.box(self, Vector3(0.004, 0.003, 0.05), Vector3(x, 0.0125, 0.005), Mats.solid(Color(0.25, 0.2, 0.12), 0.5, 0.6))
			for sx in [-0.068, 0.068]:
				Geo.cyl(self, 0.006, 0.004, Vector3(sx, 0.013, 0.03), Mats.chrome(), Vector3.ZERO, 8)
			_hit(Vector3(0.3, 0.08, 0.2), Vector3(0, 0.03, 0))
		"B":   # bundle tied with brown waxed cord
			Geo.box(self, Vector3(0.2, 0.04, 0.14), Vector3(0, 0.02, 0), paper)
			var cord := Mats.solid(Color(0.36, 0.24, 0.12), 0.35)
			Geo.box(self, Vector3(0.21, 0.006, 0.008), Vector3(0, 0.043, 0), cord)
			Geo.box(self, Vector3(0.008, 0.006, 0.15), Vector3(0.02, 0.043, 0), cord)
			Geo.cyl(self, 0.01, 0.008, Vector3(0.02, 0.047, 0), cord, Vector3.ZERO, 8)
			_hit(Vector3(0.3, 0.1, 0.22), Vector3(0, 0.03, 0))
		"C":   # splintered wood edge with a tuft of navy fibres
			Geo.box(self, Vector3(0.22, 0.03, 0.06), Vector3(0, 0.015, 0), Mats.wood())
			Geo.box(self, Vector3(0.05, 0.012, 0.012), Vector3(0.06, 0.036, 0.02), Mats.wood(), Vector3(0, 25, 18))
			for i in 5:
				Geo.box(self, Vector3(0.03, 0.0015, 0.0015), Vector3(0.07 + i * 0.002, 0.038 + i * 0.002, 0.018 + i * 0.003), Mats.solid(Color(0.08, 0.12, 0.32), 0.9), Vector3(0, i * 17, 0))
			_hit(Vector3(0.3, 0.1, 0.18), Vector3(0, 0.03, 0))
		"D":   # envelope or tin resealed with two diagonal-cut strips of paper tape
			Geo.box(self, Vector3(0.22, 0.01, 0.15), Vector3(0, 0.005, 0), paper)
			var tape := Mats.solid(Color(0.66, 0.5, 0.3), 0.7)
			Geo.box(self, Vector3(0.12, 0.002, 0.035), Vector3(0.0, 0.011, 0.0), tape, Vector3(0, 45, 0))
			Geo.box(self, Vector3(0.12, 0.002, 0.035), Vector3(0.012, 0.0125, 0.012), tape, Vector3(0, 40, 0))
			_hit(Vector3(0.3, 0.08, 0.22), Vector3(0, 0.03, 0))
		"E", "F":   # register or sheet; violet entry or clipped corner
			Props.spawn(self, "case_folio", Vector3.ZERO, 0, false)
			var t := Geo.label(self, String(data.get("title", "")).to_upper(), Vector3(0, 0.0142, 0.045), Vector3(-90, 0, 0), 28, 0.0006, Color(0.94, 0.91, 0.80))
			t.width = 300
			t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			if code == "E":
				Geo.box(self, Vector3(0.09, 0.0008, 0.006), Vector3(0.03, 0.0146, -0.06), Mats.solid(Color(0.45, 0.2, 0.6), 0.8))
			else:
				Geo.box(self, Vector3(0.03, 0.002, 0.03), Vector3(0.085, 0.0146, -0.13), Mats.solid(Color(0.08, 0.08, 0.08), 0.9), Vector3(0, 45, 0))
			_hit(Vector3(0.28, 0.07, 0.34), Vector3(0, 0.03, 0))
		_:
			Props.spawn(self, "case_folio", Vector3.ZERO, 0, false)
			_hit(Vector3(0.28, 0.07, 0.34), Vector3(0, 0.03, 0))


func _hit(dimensions: Vector3, center: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = dimensions
	set_meta(&"focus_radius",minf(.16,maxf(dimensions.x,dimensions.z)*.46))
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = center
	add_child(collision)


func _print(file: String, size_m: Vector2, center: Vector3, flat: bool, glow := false, alpha := false) -> void:
	var image: Texture2D = load(PRINTS + file + ".png")
	var paper := StandardMaterial3D.new()
	paper.albedo_texture = image
	paper.roughness = 0.94
	paper.metallic_specular=.14
	if alpha:
		paper.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		paper.alpha_scissor_threshold = 0.33
	if glow:
		paper.emission_enabled = true
		paper.emission_texture = image
		paper.emission_energy_multiplier = 0.27
	var quad := QuadMesh.new()
	quad.size = size_m
	Geo.mesh(self, quad, paper, center, Vector3(-90, 0, 0) if flat else Vector3.ZERO, false)


func focus_label(action: String) -> String:
	if data.has("plate"):action = "Exhibit %s — %s" % [data.plate,action]
	if not is_instance_valid(ticket): return action
	var title := String(data.get("title","")).strip_edges().get_slice("\n",0)
	if title.is_empty() or title.contains("item."): return action
	if title.length() > 42: title = title.get_slice(" · ",0)
	if title.length() > 42:
		var cut := title.rfind(" ",39)
		title = title.left(cut if cut > 24 else 39).strip_edges() + "…"
	return action + "  ·  " + title

func needs_contact() -> bool:
	return not collected and (kind in ["sample","print"] or (kind=="trait" and data.get("method","")=="sample"))

func in_tool_range() -> bool:
	if not needs_contact():return true
	var scene:=get_tree().current_scene
	if not scene or not scene.has_method("_equip"):return true
	var arm=scene.get("held_model")
	return not is_instance_valid(arm) or arm.actor==null or arm.sample_offset(self).is_finite()

func get_prompt() -> String:
	if _busy:
		return ""
	if collected and kind not in ["phone","terminal","seat"]:
		return "Review evidence"
	if data.get("seal",false):return data.get("prompt","Inspect seal under flashlight")
	match kind:
		"phone": return "Call a witness"
		"seat": return "Check the witness view"
		"sample": return "Swab blood"
		"print": return "Brush for prints"
		"tape": return "Collect recording"
		"photo": return "Inspect photograph"
		"trait":
			match String(data.get("method","")):
				"photo": return "Photograph detail"
				"sample":
					if int(data.get("trace_model",-1)) in [0,4]:return "Lift hairs with tape"
					return "Lift fibres with tape" if data.get("control_tool",data.get("trait")) == "C" else "Take cord with tweezers"
			return "Inspect trace"
		"terminal": return ""
	return "Read document"


func interact(_player: Node) -> void:
	if _busy:
		return
	var owner_scene:=get_tree().current_scene
	if owner_scene and owner_scene.has_method("_taking_sample") and owner_scene._taking_sample():return
	var working:=needs_contact()
	var arm=owner_scene.get("held_model") if working and owner_scene and owner_scene.has_method("_equip") else null
	if is_instance_valid(arm) and arm.actor==null:arm=null
	if kind == "trait" and not collected:
		var method := String(data.get("method", ""))
		if method == "sample":
			var fibres: bool = data.get("control_tool",data.get("trait")) == "C"
			var tool := "lift_tape" if fibres else "tweezers"
			var scene := get_tree().current_scene
			if scene and scene.has_method("_equip") and scene.file.held_tool != tool:
				scene._equip(tool)
				if scene.file.c.get("diff",scene.file.c.get("level",0))!=0 or not GameState.assist_tools:
					GameState.show_message(("Lifting tape ready. Interact again to lift the hairs." if int(data.get("trace_model",-1)) in [0,4] else tr("Lifting tape ready. Interact again to lift the fibres.")) if fibres else tr("Tweezers ready. Interact again to take a piece of cord."), 3)
					return
			if arm and not arm.plan(self):return
			_busy = true
			var held: Node3D = scene.get("held_model") if scene and scene.has_method("_equip") else get_meta("practice_grip",null) if has_meta("practice_grip") else null
			var contact := Vector3(.073,.045,.023) if fibres else Vector3(.02,.048,0)
			if data.get("supplement",false):contact=Vector3(0,.005,0)
			var tip:=_contact_anchor(tool,held)
			tip.rotation_degrees = Vector3(156,0,12)
			tip.position = contact + Vector3(.025,.075,.04)
			if is_instance_valid(held):held.follow_tip(tip)
			if arm:await arm.begin_stroke()
			if arm and arm.interrupted:
				await arm.finish_stroke()
				tip.queue_free()
				_busy=false
				return
			var motion := create_tween().set_ease(Tween.EASE_IN_OUT)
			motion.tween_property(tip,"position",contact,.27).set_trans(Tween.TRANS_SINE)
			if fibres:
				motion.tween_interval(.12)
			elif is_instance_valid(held):
				motion.tween_method(held.press_jaws,0.,1.,.12).set_trans(Tween.TRANS_SINE)
			else:
				motion.tween_property(tip.get_meta("JawLeft"),"rotation:z",-.012,.12)
				motion.parallel().tween_property(tip.get_meta("JawRight"),"rotation:z",.012,.12)
			motion.tween_callback(GameState.play_3d.bind("sample_seal",global_position,-9.0))
			motion.tween_property(tip,"position",contact + Vector3(.05,.10,.07),.29).set_trans(Tween.TRANS_SINE)
			await motion.finished
			if arm and not await arm.finish_stroke():
				tip.queue_free()
				_busy=false
				return
			tip.hide()
			tip.queue_free()
			if is_instance_valid(held) and scene.has_method("_equip") and held == scene.held_model and scene._can_act():held.show()
			_busy = false
		elif method == "photo":
			_busy = true
			var scene:=get_tree().current_scene
			var grip:Node3D=scene.get("held_model") if scene and scene.has_method("_equip") else null
			var restore:=""
			if is_instance_valid(grip):
				restore=grip.tool
				scene.item_transition=true
				grip.change_tool("camera")
				await get_tree().create_timer(.47,true).timeout
				if not is_inside_tree() or not is_instance_valid(grip):return
				if not scene.player.controls_enabled or get_tree().paused:
					grip.change_tool(restore)
					scene.item_transition=false
					_busy=false
					return
				grip.shutter=1.
				await get_tree().create_timer(.225).timeout
				if not is_inside_tree():return
			GameState.play_3d("flashlight_click", global_position, -10.0, 0.5)
			var flash := OmniLight3D.new()
			flash.light_energy = 6.0
			flash.omni_range = 1.6
			flash.position = Vector3(0, 0.45, 0.2)
			add_child(flash)
			var ft := create_tween()
			ft.tween_property(flash, "light_energy", 0.0, 0.18)
			await ft.finished
			flash.queue_free()
			if scene and scene.has_method("store_photo") and DisplayServer.get_name()!="headless":
				await scene.capture_field(evidence_id)
			if is_instance_valid(grip):
				grip.change_tool(restore)
				scene.item_transition=false
			_busy = false
		used.emit(evidence_id)
		return
	if kind in ["print","sample"] and not collected:
		var scene:=get_tree().current_scene
		if scene and scene.has_method("_equip") and scene.file.held_tool!=kind:
			scene._equip(kind)
			if scene.file.c.get("diff",scene.file.c.get("level",0))!=0 or not GameState.assist_tools:
				GameState.show_message(tr("Swab ready. Interact with the stain to collect a sample.") if kind=="sample" else tr("Brush ready. Interact with the trace to lift the print."),3)
				scene._autosave()
				return
	if kind == "print" and not collected:
		if arm and not arm.plan(self):return
		_busy = true
		GameState.play_3d("paper", global_position, -10.0, 1.4)
		var brush := _place_tool(Vector3(-.034,.069,.014))
		if arm:await arm.begin_stroke()
		if arm and arm.interrupted:
			await arm.finish_stroke()
			brush.queue_free()
			_busy=false
			return
		var mo := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		mo.tween_property(brush,"position",Vector3(-.034,.031,0),.18)
		# A continuous sweep reverses smoothly, keeping the bristles on the trace.
		mo.tween_method(_brush_stroke.bind(brush),0.,1.,.88).set_trans(Tween.TRANS_LINEAR)
		mo.tween_property(brush,"position",Vector3(-.023,.069,.017),.12)
		await mo.finished
		if arm and not await arm.finish_stroke():
			brush.queue_free()
			_busy=false
			return
		_withdraw_tool(brush)
		_busy = false
	if kind == "sample" and not collected:
		if arm and not arm.plan(self):return
		_busy = true
		GameState.play_3d("sample_seal", global_position, -6.0)
		var swab := _place_tool(Vector3(.039,.062,.032))
		if arm:await arm.begin_stroke()
		if arm and arm.interrupted:
			await arm.finish_stroke()
			swab.queue_free()
			_busy=false
			return
		var motion := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		motion.tween_property(swab,"position",Vector3(.031,.006,0),.20)
		motion.tween_method(_swab_stroke.bind(swab),0.,1.,.54).set_trans(Tween.TRANS_LINEAR)
		motion.tween_property(swab,"position",Vector3(.036,.054,.024),.16)
		await motion.finished
		if arm and not await arm.finish_stroke():
			swab.queue_free()
			_busy=false
			return
		_withdraw_tool(swab)
		_busy = false
	if kind in ["print","sample"] and not collected:
		var scene:=get_tree().current_scene
		if scene and scene.has_method("_equip") and (scene.file.held_tool!=kind or not scene._can_act()):return
	used.emit(evidence_id)

func _brush_stroke(t:float,brush:Node3D)->void:
	brush.position=Vector3(-.034*cos(TAU*3.*t),.031,.009*sin(PI*t)**2)

func _swab_stroke(t:float,swab:Node3D)->void:
	# Two connected passes with a small transverse offset and stationary ends.
	var u:=TAU*t
	swab.position=Vector3(.031*cos(u),.006,.010*sin(u)*sin(PI*t))

func _contact_anchor(id:String,held:Node3D)->Node3D:
	if not is_instance_valid(held):
		return preload("res://scripts/cases/pavilion_fittings.gd").working_tool(self,id)
	# The hand has its own depth buffer. Only track the actual 3D contact point here.
	var point:=Node3D.new()
	add_child(point)
	return point

func _place_tool(start: Vector3) -> Node3D:
	var scene:=get_tree().current_scene
	var held:Node3D=scene.get("held_model") if scene and scene.has_method("_equip") else get_meta("practice_grip",null) if has_meta("practice_grip") else null
	var tool:=_contact_anchor(kind,held)
	tool.rotation_degrees=Vector3(156,0,12)
	tool.position=start
	if is_instance_valid(held):held.follow_tip(tool)
	return tool

func _withdraw_tool(tool:Node3D)->void:
	tool.hide()
	tool.queue_free()
	var scene:=get_tree().current_scene
	if scene and scene.has_method("_equip") and is_instance_valid(scene.held_model) and scene._can_act():
		scene.held_model.show()

func _mount_strip()->void:
	# The cover hides both the code and the physical cuts until it has been lifted.
	var paper:=Mats.solid(Color("#cec19f"),.93)
	var film:=Mats.solid(Color("#3a281d"),.37)
	Geo.box(self,Vector3(.188,.001,.087),Vector3(0,.014,-.058),paper,Vector3.ZERO,false)
	impression=Geo.node(self,Vector3(0,.016,-.058))
	var row:Dictionary
	var edge:String
	if data.has("experiment"):
		var cuts:Dictionary={"pane":["I","II"],"wheels":["K","J"],"splice":["41","42"],"carbon":["19","20"],
			"strap":["3","2"],"gate":["A / 3","A / 5"],"practice":["L","P"],"hook":["V","U"]}
		var cut:String=cuts[data.experiment][int(data.setting)]
		row={"seal":cut,"mark":int(cut)-1 if data.experiment=="strap" else 1+int(data.setting)}
		edge="stud" if data.apparatus=="lift" else "film"
	else:
		row=data.facts[0]
		edge=data.edge_type
	var serial:=Geo.label(impression,row.seal,Vector3(-.052,.0008,0),Vector3(-90,0,0),36,.00066,Color("#342a1e"))
	serial.outline_size=0
	Geo.box(impression,Vector3(.090,.002,.048),Vector3(.024,0,0),film,Vector3.ZERO,false)
	if edge=="notch":
		for i in 5:
			if i==1 or (i==3 and int(row.mark)==1):continue
			Geo.box(impression,Vector3(.013,.002,.0096),Vector3(.075,0,-.0192+i*.0096),film,Vector3.ZERO,false)
	else:
		for i in int(row.mark)+1:
			var at:=Vector3(.023+i*.021,.0016,0)
			if edge=="stud":
				Geo.cyl(impression,.007,.002,at,Mats.solid(Color("#be964a"),.43,.68),Vector3.ZERO,16)
			else:Geo.box(impression,Vector3(.006,.0007,.045),at,paper,Vector3.ZERO,false)
	for i in 8:
		Geo.box(impression,Vector3(.005,.0004,.003),Vector3(-.015+i*.011,.0013,-.019),paper,Vector3.ZERO,false)
	impression.hide()
	sleeve=Geo.node(self,Vector3(0,.019,-.102))
	Geo.box(sleeve,Vector3(.189,.002,.089),Vector3(0,0,.0445),Mats.solid(Color("#825f42"),.91),Vector3.ZERO,false)
	Geo.box(sleeve,Vector3(.025,.001,.090),Vector3(-.061,.0016,.044),Mats.solid(Color("#90372a"),.61),Vector3.ZERO,false)
	var stamp:=Geo.label(sleeve,"SEALED",Vector3(.019,.0017,.049),Vector3(-90,0,0),33,.00071,Color("#fff0c8"))
	stamp.outline_size=0

func lift_guard(arm)->bool:
	if not is_instance_valid(arm) or arm.actor==null:
		await reveal_edge()
		return true
	if not arm.plan(self):return false
	var tip:=_contact_anchor("tweezers",arm)
	var end:=Vector3(.048,.021,-.016)
	tip.position=end+Vector3(.018,.075,.025)
	tip.rotation_degrees=Vector3(156,0,12)
	arm.follow_tip(tip)
	await arm.begin_stroke()
	if not arm.interrupted:
		var move:=create_tween().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
		move.tween_property(tip,"position",end,.23)
		move.tween_method(arm.press_jaws,0.,1.,.11)
		move.tween_callback(impression.show)
		move.tween_property(sleeve,"rotation:x",-1.56,.36)
		move.parallel().tween_property(tip,"position",Vector3(.048,.105,-.101),.36)
		move.tween_callback(GameState.play_3d.bind("paper",global_position,-12.))
		move.tween_method(arm.press_jaws,1.,0.,.11)
	var done:bool=await arm.finish_stroke()
	tip.queue_free()
	if not done:
		sleeve.rotation.x=0.
		impression.hide()
	return done

func _case_model()->void:
	var blue:=Mats.solid(Color("#203e63"),.63)
	var rim:=Mats.solid(Color("#122438"),.53)
	var steel:=Mats.solid(Color("#968971"),.34)
	var bright:=Mats.solid(Color("#d0c4aa"),.32)
	Geo.box(self,Vector3(.229,.056,.182),Vector3(0,.028,0),blue,Vector3.ZERO,false)
	Geo.box(self,Vector3(.231,.006,.184),Vector3(0,.055,0),rim,Vector3.ZERO,false)
	Geo.box(self,Vector3(.229,.018,.182),Vector3(0,.066,0),blue,Vector3.ZERO,false)
	for side in [-1,1]:
		Geo.box(self,Vector3(.006,.003,.16),Vector3(side*.1,.076,0),rim,Vector3.ZERO,false)
		Geo.box(self,Vector3(.038,.013,.01),Vector3(side*.07,.056,-.091),steel,Vector3.ZERO,false)
		Geo.box(self,Vector3(.018,.012,.018),Vector3(side*.104,.069,.081),steel,Vector3.ZERO,false)
	Geo.box(self,Vector3(.086,.003,.038),Vector3(-.037,.076,0),steel,Vector3.ZERO,false)
	var serial:=Geo.label(self,data.stamp,Vector3(-.037,.078,0),Vector3(-90,0,0),37,.00081,Color("#1a1918"))
	serial.outline_size=0
	serial.shaded=true
	for i in (3 if data.stamp=="H7" else 2):
		Geo.box(self,Vector3(.006,.004,.006),Vector3(.043+.016*i,.076,0),bright,Vector3.ZERO,false)
	Geo.box(self,Vector3(.028,.004,.028),Vector3(0,.077,.068),steel,Vector3.ZERO,false)
	Geo.box(self,Vector3(.003,.003,.042),Vector3(.012,.081,.072),Mats.solid(Color("#ab5527"),.5),Vector3.ZERO,false)
	sleeve=Geo.node(self,Vector3(0,.081,.059))
	Geo.box(sleeve,Vector3(.019,.006,.043),Vector3(0,.004,.021),bright,Vector3.ZERO,false)
	Geo.box(sleeve,Vector3(.023,.011,.008),Vector3(0,.005,.041),steel,Vector3.ZERO,false)
	sleeve.rotation.x=-1.24
	_hit(Vector3(.24,.114,.21),Vector3(0,.057,0))
	add_to_group("field_records")

func _cycle_catch()->void:
	var motion:=create_tween()
	if int(data.fit_test)==2:
		motion.tween_property(sleeve,"rotation:x",-.59,.33).set_trans(Tween.TRANS_SINE)
		motion.tween_callback(GameState.play_3d.bind("flashlight_click",global_position,-6.,.84))
		motion.tween_interval(.26)
	motion.tween_property(sleeve,"rotation:x",0.,.36).set_trans(Tween.TRANS_SINE)
	motion.tween_callback(GameState.play_3d.bind("flashlight_click",global_position,-6.,.97))
	motion.tween_interval(.45)
	await motion.finished

func reveal_edge()->void:
	if data.has("experiment") and data.apparatus=="light":
		signal_lens.show()
		sleeve.rotation.x=-.83
		await _cycle_unit()
		return
	if data.has("fit_test"):
		await _cycle_catch()
		return
	if not is_instance_valid(sleeve):return
	impression.show()
	var animation:=create_tween()
	animation.tween_property(sleeve,"rotation:x",-1.56,.33).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	animation.tween_interval(.43)
	await animation.finished

var signal_lens:Node3D
var desk_button:Node3D

func _test_unit()->void:
	var coat:=Mats.solid(Color("#475954"),.52,.24)
	var ivory:=Mats.solid(Color("#c5b794"),.67)
	var steel:=Mats.solid(Color("#756f60"),.34,.73)
	var dark:=Mats.solid(Color("#241f1a"),.55)
	Geo.box(self,Vector3(.229,.036,.158),Vector3(0,.018,0),coat)
	Geo.box(self,Vector3(.221,.005,.150),Vector3(0,.038,0),steel,Vector3.ZERO,false)
	Geo.box(self,Vector3(.214,.002,.142),Vector3(0,.042,0),ivory,Vector3.ZERO,false)
	for sx in [-1,1]:
		for sz in [-1,1]:
			var p:=Vector3(.098*sx,.044,.061*sz)
			Geo.cyl(self,.004,.002,p,steel,Vector3.ZERO,10)
			Geo.box(self,Vector3(.006,.0005,.001),p+Vector3.UP*.0012,dark,Vector3.ZERO,false)
	var legend:String={"round":"04    /    CALL","blackout":"AISLE    /    TEST","weight":"ZERO    /    KG","door":"DOOR    /    LOAD"}[data.experiment]
	var title:=Geo.label(self,legend,Vector3(0,.0437,-.053),Vector3(-90,0,0),35,.00068,Color("#202321"))
	title.outline_size=0
	title.shaded=true
	Geo.cyl(self,.021,.005,Vector3(-.059,.046,-.005),dark,Vector3.ZERO,28)
	signal_lens=Geo.node(self,Vector3(-.059,.049,-.005))
	var amber:=Mats.solid(Color("#ff9d27"),.26).duplicate() as StandardMaterial3D
	amber.emission_enabled=true
	amber.emission=Color("#ff7317")
	amber.emission_energy_multiplier=1.5
	Geo.cyl(signal_lens,.016,.009,Vector3.ZERO,amber,Vector3.ZERO,32)
	desk_button=Geo.node(self,Vector3(-.059,.049,.043))
	Geo.box(desk_button,Vector3(.043,.011,.021),Vector3.ZERO,coat,Vector3.ZERO,false)
	var mute:=Geo.label(desk_button,"MUTE" if data.experiment=="round" else "TEST",Vector3(0,.006,0),Vector3(-90,0,0),19,.00054,Color("#f5e8cb"))
	mute.outline_size=0
	Geo.box(self,Vector3(.069,.004,.085),Vector3(.043,.045,.009),coat,Vector3.ZERO,false)
	Geo.box(self,Vector3(.012,.002,.065),Vector3(.043,.048,.009),dark,Vector3.ZERO,false)
	Geo.cyl(self,.009,.048,Vector3(.043,.054,-.012),steel,Vector3(0,0,90),18)
	sleeve=Geo.node(self,Vector3(.043,.054,-.012))
	Geo.box(sleeve,Vector3(.008,.006,.052),Vector3(0,0,.026),steel,Vector3.ZERO,false)
	Geo.box(sleeve,Vector3(.032,.014,.013),Vector3(0,0,.050),dark,Vector3.ZERO,false)
	sleeve.rotation.x=-.83
	_hit(Vector3(.24,.112,.166),Vector3(0,.056,0))
	add_to_group("field_records")

func _cycle_unit()->void:
	var t:=create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(desk_button,"position:y",.044,.13)
	t.tween_callback(GameState.play_3d.bind("flashlight_click",global_position,-6.,.79))
	t.tween_property(desk_button,"position:y",.049,.21)
	t.tween_interval(.62)
	t.tween_property(sleeve,"rotation:x",-.055,.33)
	t.tween_callback(GameState.play_3d.bind("flashlight_click",global_position,-6.,1.04))
	t.tween_callback(signal_lens.hide)
	if data.experiment=="door" and data.setting==1:
		t.tween_property(sleeve,"rotation:x",-.83,.16)
		t.tween_callback(signal_lens.show)
	t.tween_interval(.51)
	await t.finished
