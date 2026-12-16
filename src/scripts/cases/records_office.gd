extends Node3D
const Office = preload("res://scripts/cases/records_office_world.gd")
const File = preload("res://scripts/cases/case_file.gd")
var world: Office
var player: Player
var hud: CanvasLayer
var hint: Label
var badge:=PanelContainer.new()
var record:=Label.new()
var advancement:=ProgressBar.new()
var quick_host:Control
const Shop:=preload("res://scripts/cases/field_shop.gd")
const Card:=preload("res://scripts/cases/terminal_palette.gd")
const DispatchBoard = preload("res://scripts/cases/field_dispatch_board.gd")
var surface: SubViewport
var travel: Tween
var board: CaseMenu
var desk_page: CaseMenu
var page: Control
var camera: Camera3D
var focus_text := ""
const Drill = preload("res://scripts/cases/office_practice.gd")
func start_drill() -> void:
	desk_page.hide()
	enable_desk()
	var mat := Geo.node(world,Vector3(-3.42,.998,-.362),90)
	Geo.box(mat,Vector3(1.14,.025,.57),Vector3.ZERO,Mats.leather(Color("#524638")))
	camera.fov=48
	camera.global_position=Vector3(-2.79,1.97,-.362)
	camera.look_at(mat.global_position,Vector3.UP)
	camera.make_current()
	var exercise := Drill.new()
	hud.add_child(exercise)
	page=exercise
	exercise.closed.connect(close_page)
	exercise.start(camera,mat)


## The open page came from the office menu: Esc returns to the menu, not to the room.
var from_menu := false

func _ready() -> void:
	if not GameState.profile_ready:
		return
	get_tree().paused = false
	for option in OS.get_cmdline_user_args():
		if not OS.has_feature("editor"):break
		if option == "--story-benchmark" or option.begins_with("--case-code="):
			# Consume command-line dispatch once. Returning from a result must reopen the office.
			if get_tree().has_meta("initial_dispatch"):continue
			get_tree().set_meta("initial_dispatch",true)
			set_process_unhandled_input(false)
			var scene := "game" if option == "--story-benchmark" else "case_game"
			GameState.change_scene.call_deferred("res://scenes/%s.tscn" % scene)
			return
	var args := OS.get_cmdline_user_args()
	if OS.has_feature("editor") and ("--verify-hospital" in args or "--verify-address" in args) and not DataDir.is_default():
		var replay := load("res://scripts/dev/verify_address_route.gd" if "--verify-address" in args else "res://scripts/dev/verify_hospital_route.gd") as GDScript
		if replay and replay.can_instantiate():
			get_tree().root.add_child.call_deferred(replay.new())
		else:
			push_error("Route verification driver could not start")
			get_tree().quit(1)
			return
	world = Office.new()
	player = Player.new()
	hud = CanvasLayer.new()
	hint = Label.new()
	surface = SubViewport.new()
	desk_page = CaseMenu.new()
	camera = Camera3D.new()
	CaseMenu.warm_board_art()
	Career.reconcile()
	add_child(world)
	world.office(CaseSession.archive())
	world.station_selected.connect(open_station)
	player.position = Vector3(0,.05,2.7)
	add_child(player)
	player.flashlight_on = false
	player.focus_changed.connect(update_hint)
	add_child(camera)
	player.cam.make_current()
	add_child(hud)
	desk_page.retained = true
	desk_page.hide()
	hud.add_child(desk_page)
	desk_page.prepare_handbook()
	desk_page.closed.connect(close_page)
	desk_page.dispatch_requested.connect(switch_station.bind("locations"))
	desk_page.practice_requested.connect(start_drill)
	desk_page.equipment_changed.connect(update_equipment)
	hud.add_child(hint)
	_prepare_badge()
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -78
	hint.offset_bottom = -24
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.add_theme_font_override("font",preload("res://assets/fonts/CrimsonText-SemiBold.ttf"))
	hint.add_theme_color_override("font_color",Color("#fff4d8"))
	hint.add_theme_color_override("font_outline_color", Color("#161811da"))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.add_theme_constant_override("outline_size",5)
	hint.add_theme_font_size_override("font_size",22)
	update_hint("")
	GameState.set_fade(0)
	surface.size = Vector2i(3200,900)
	surface.disable_3d = true
	surface.gui_disable_input = false
	surface.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(surface)
	install_board()
	world.set_board_texture(surface.get_texture())
	get_viewport().size_changed.connect(refit_board)
	CaseMenu.issued_tool = str(Career.load_profile().get("issued_tool",""))
	update_equipment()
	if not CaseSession.return_station.is_empty():
		var target:=CaseSession.return_station
		CaseSession.return_station=""
		_show_workshop.call_deferred(target)
	elif CaseMenu.open_new_on_menu:
		CaseMenu.open_new_on_menu = false
		open_station.call_deferred("board")

func _show_workshop(target:String)->void:
	quick_kit()
	if is_instance_valid(quick_host) and quick_host.has_node("EquipmentSkins"):
		var book=quick_host.get_node("EquipmentSkins")
		book._tab(2)
		if target=="try":book._trial(8)

func install_board() -> void:
	if is_instance_valid(board):
		surface.remove_child(board)
		board.queue_free()
	board = DispatchBoard.new()
	board.retained = true
	surface.add_child(board)
	board.closed.connect(close_page)
	board.face_requested.connect(view_face)
	board.continue_requested.connect(continue_case)
	board.relayout_requested.connect(_relayout, CONNECT_DEFERRED)

## Large text changed on the order: rebuild the board at the new size and stay on the order.
func _relayout() -> void:
	install_board()
	update_equipment()
	page = board
	view_face(1)

## Continue Case from the board or the office menu: the saved case, unchanged.
func continue_case() -> void:
	var save := File.load_save()
	if save.is_empty():
		update_equipment()
		return
	CaseSession.pending_save = save
	GameState.change_scene("res://scenes/case_game.tscn")

func _prepare_badge() -> void:
	hud.add_child(badge)
	badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
	badge.position=Vector2(24,22)
	badge.add_theme_stylebox_override("panel",Card.panel(Color("#0c1a1ee6"),Color("#746648")))
	var inset:=MarginContainer.new()
	badge.add_child(inset)
	inset.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for edge:String in ["top","bottom","left","right"]:
		inset.add_theme_constant_override("margin_"+edge,10 if edge in ["top","bottom"] else 16)
	var lines:=VBoxContainer.new()
	inset.add_child(lines)
	lines.mouse_filter=Control.MOUSE_FILTER_IGNORE
	lines.add_theme_constant_override("separation",7)
	lines.add_child(record)
	record.mouse_filter=Control.MOUSE_FILTER_IGNORE
	record.add_theme_font_override("font",preload("res://assets/fonts/LiberationSans-Bold.ttf"))
	record.add_theme_color_override("font_color",Color("#ffefd1"))
	record.add_theme_font_size_override("font_size",22 if GameState.text_large else 19)
	record.add_theme_constant_override("line_spacing",3)
	lines.add_child(advancement)
	advancement.custom_minimum_size.y=5
	advancement.mouse_filter=Control.MOUSE_FILTER_IGNORE
	advancement.add_theme_stylebox_override("background",Card.panel(Color("#405352"),Color("#455959")))
	advancement.add_theme_stylebox_override("fill",Card.panel(Color("#e4af63"),Color("#f5cf95")))
	advancement.show_percentage=false
	hint.visibility_changed.connect(func():badge.visible=hint.visible)

func _refresh_badge(profile:Dictionary) -> void:
	var p:=Career.progress(profile)
	record.text="Level %d    /    %s    ·    %d Coins\n%d / %d XP    ·    %d to go    ·    %d proved\n%d XP total    /    [K] Equipment skins"%[p.level,p.rank,Career.credits(profile),p.current,p.needed,p.remaining,profile.get("closures",{}).size(),p.xp]
	advancement.value=100.*p.ratio
	badge.reset_size()

func update_equipment() -> void:
	var profile := Career.load_profile()
	_refresh_badge(profile)
	board.upgraded = Career.deck_packed(profile)
	world.display_loadout(CaseMenu.issued_tool,board.upgraded)
	board.show_maps()

func board_pose() -> Transform3D:
	var screen := get_viewport().get_visible_rect().size
	var half_height := maxf(world.BOARD_SIZE.y,world.BOARD_SIZE.x*screen.y/screen.x)*.5
	var distance := 1.13*half_height/tan(deg_to_rad(camera.fov)*.5)
	return world.board_frames[board.active_side].global_transform.translated_local(Vector3.BACK*distance)

func view_face(side:int, arriving := false) -> void:
	board.active_side = side
	if travel: travel.kill()
	var end := board_pose()
	if GameState.calm_motion:
		camera.global_transform = end
	else:
		travel = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if arriving:
			var via := end
			via.origin = Vector3(0,2.1,maxf(end.origin.z+.46,minf(camera.position.z,1.3)))
			travel.tween_property(camera,"global_transform",via,.15)
		travel.tween_property(camera,"global_transform",end,.17 if arriving else .30)
	board.open_board()

func board_point(pixel:Vector2) -> Vector3:
	var side := clampi(floori(pixel.x/1600.0),0,1)
	var uv := Vector2(pixel.x/1600.0-side,pixel.y/900.0)
	return world.board_frames[side].to_global(Vector3((uv.x-.5)*world.BOARD_SIZE.x,(.5-uv.y)*world.BOARD_SIZE.y,0))

func refit_board() -> void:
	if is_instance_valid(board) and page == board:
		if travel: travel.kill()
		camera.global_transform = board_pose()
		board.refresh_surface()

func quick_kit() -> void:
	if is_instance_valid(quick_host) or not is_instance_valid(player):return
	if is_instance_valid(page) and page==desk_page:
		if desk_page._language_page==desk_page.show_kit:Shop.open(desk_page,update_equipment,desk_page.show_kit)
		return
	if is_instance_valid(page) and page!=board:return
	enable_desk()
	PerfGovernor.reading=true
	quick_host=Control.new()
	hud.add_child(quick_host)
	quick_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Shop.open(quick_host,update_equipment,_leave_shop)

func _leave_shop() -> void:
	quick_host.queue_free()
	quick_host=null
	if page==board:
		board.open_board()
		return
	close_page()

func _input(event: InputEvent) -> void:
	if is_instance_valid(quick_host) or (is_instance_valid(desk_page) and desk_page.has_node("EquipmentSkins")):return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_K:
		var focus:=get_viewport().gui_get_focus_owner()
		if focus is LineEdit or focus is TextEdit:return
		if not is_instance_valid(page) or page==board or (page==desk_page and desk_page._language_page==desk_page.show_kit):
			get_viewport().set_input_as_handled()
			quick_kit()
			return
	if is_instance_valid(world) and is_instance_valid(page) and page==world.review.tools:
		if world.review.touch(event):get_viewport().set_input_as_handled()
		return
	if not is_instance_valid(board) or page != board:
		return
	# Esc steps back one level: dispatch order -> addresses -> office.
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if board.active_side == 1: view_face(0)
		else: close_page()
		return
	# Space zooms to the board in the room, but on the board it presses the focused control.
	if event.is_action_pressed("planning_board") and not event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		close_page()
		return
	if event.is_action_pressed("journal"):
		get_viewport().set_input_as_handled()
		switch_station("practice")
		return
	if event is InputEventMouse:
		var origin := camera.project_ray_origin(event.position)
		var direction := camera.project_ray_normal(event.position)
		var frame: Node3D = world.board_frames[board.active_side]
		var local_origin := frame.to_local(origin)
		var local_dir := frame.global_transform.basis.inverse()*direction
		var hit: Variant = Plane(Vector3.BACK,0).intersects_ray(local_origin,local_dir)
		if hit == null: return
		var uv := Vector2(.5+hit.x/world.BOARD_SIZE.x,.5-hit.y/world.BOARD_SIZE.y)
		# An event outside this face must not click the other half of the texture.
		if not Rect2(0,0,1,1).has_point(uv): uv = Vector2(-4,-4)
		var mapped := event.duplicate() as InputEventMouse
		mapped.position = Vector2((uv.x+board.active_side)*1600.0,uv.y*900.0)
		mapped.global_position = mapped.position
		surface.push_input(mapped,true)
		board.refresh_surface()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey or event is InputEventJoypadButton:
		surface.push_input(event,true)
		board.refresh_surface()
		get_viewport().set_input_as_handled()

func update_hint(label: String) -> void:
	focus_text = label
	if Player.pointer_walk and label=="":
		hint.text = "Click to aim   ·   Use or right-click to interact   ·   Esc  Office menu"
	elif player.out_of_reach:
		hint.text = label
	elif label != "":
		hint.text = key_for("interact") + "   " + label
	else:
		hint.text = tr("office.hint").format({"board":key_for("planning_board"),"book":key_for("journal")})
		hint.text+="   ·   B   Evidence wall"
		if File.has_save():
			hint.text += "   ·   " + tr("menu.continue")

func key_for(action: String) -> String:
	return preload("res://scripts/cases/case_brief.gd").key_name(action)

func _unhandled_input(event: InputEvent) -> void:
	if is_instance_valid(quick_host) or (is_instance_valid(desk_page) and desk_page.has_node("EquipmentSkins")):return
	if page is Drill: return
	if not is_instance_valid(player) or not player.is_inside_tree() or (event is InputEventKey and event.echo):
		return
	var focus := get_viewport().gui_get_focus_owner()
	if focus is LineEdit or focus is TextEdit:
		return
	if event is InputEventKey and event.pressed and event.keycode==KEY_B:
		if is_instance_valid(page):close_page()
		else:open_station("wall")
	elif event.is_action_pressed("planning_board"):
		if is_instance_valid(page): close_page()
		else: open_station("board")
	elif event.is_action_pressed("journal"):
		if is_instance_valid(page): close_page()
		else: open_station("practice")
	elif event.is_action_pressed("ui_cancel"):
		# one level back: a page opened from the office menu returns to the menu
		if is_instance_valid(page) and from_menu: switch_station("menu")
		elif is_instance_valid(page): close_page()
		else: open_station("menu")
	else:
		return
	get_viewport().set_input_as_handled()

func enable_desk() -> void:
	player.set_controls(false)
	player.look_enabled = false
	GameState.free_cursor()
	hint.hide()

func close_page() -> void:
	from_menu = false
	if travel: travel.kill()
	if is_instance_valid(page) and page != board:
		page.hide()
		if page != desk_page:
			page.queue_free()
	page = null
	PerfGovernor.reading = false
	player.set_controls(true)
	player.look_enabled = true
	player.cam.make_current()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hint.show()
	update_hint("")

func open_station(id: String) -> void:
	if is_instance_valid(page) or is_instance_valid(quick_host):
		return
	enable_desk()
	if id in ["wall","dry"]:
		page=world.review.show_board(self,id)
		PerfGovernor.reading=true
		return
	if id in ["locations","dispatch","board"]:
		if board.current_large != GameState.text_large:
			install_board()
		page = board
		PerfGovernor.reading = true
		camera.fov = player.cam.fov
		camera.global_transform = player.cam.global_transform
		camera.make_current()
		var side := int(board.active_side)
		if id == "locations": side = 0
		elif id == "dispatch": side = 1
		view_face(side,true)
		return
	if id in ["archive","folder","kit","practice"]:
		var menu := desk_page
		page = menu
		menu.show()
		if id=="kit":
			GameState.play_3d("latch_press", Vector3(3.44,1,-1.45),-19)
			menu.show_kit()
		elif id=="practice":
			GameState.play_3d("paper",Vector3(-3.48,1,-.58),-18)
			menu.show_handbook()
		else:
			GameState.play_3d("drawer_slide",Vector3(-4.15,1,-3.27),-19)
			menu.show_archive()
		return
	var panel := PanelContainer.new()
	page = panel
	panel.theme = UITheme.paper_theme()
	hud.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = 530
	column.add_theme_constant_override("separation",8)
	panel.add_child(column)
	if id == "settings":
		column.add_child(SettingsPanel.new())
	elif id == "credits":
		column.add_child(CreditsPanel.new())

	else:
		var unit := UITheme.label("COLD CASE UNIT     /     "+ProjectSettings.get_setting("application/config/version","")+"    ·    "+ProjectSettings.get_setting("application/config/build_id",""),19)
		unit.theme_type_variation = "KeyLabel"
		column.add_child(unit)
		column.add_child(UITheme.title_label(tr("office.title"),48))
		if File.has_save():
			column.add_child(UITheme.button("Continue Case",continue_case))
		column.add_child(UITheme.button("Dispatch board",switch_station.bind("board")))
		column.add_child(UITheme.button("Practice & field guide",switch_station.bind("practice")))
		column.add_child(UITheme.button("Pointer walking   ·   "+("On" if Player.pointer_walk else "Off"),func():
			Player.pointer_walk=not Player.pointer_walk
			close_page()))
		column.add_child(UITheme.button(tr("menu.archive"),switch_station.bind("archive")))
		column.add_child(UITheme.button(tr("menu.settings"),switch_station.bind("settings")))
		column.add_child(UITheme.button(tr("menu.credits"),switch_station.bind("credits")))
		column.add_child(UITheme.button("Quit to Desktop",GameState.quit_game))
	column.add_child(UITheme.button(tr("select.back"),func() -> void:
		if from_menu: switch_station("menu")
		else: close_page()))
	panel.reset_size()
	panel.position = (get_viewport().get_visible_rect().size - panel.size)*.5
	for b in column.find_children("*","Button",true,false):
		if b.is_visible_in_tree():
			(b as Button).grab_focus.call_deferred()
			break

func switch_station(id: String) -> void:
	close_page()
	open_station(id)
	from_menu = id != "menu"

func _exit_tree() -> void:
	CaseMenu.collect_art(true)
	if is_instance_valid(surface):surface.render_target_update_mode=SubViewport.UPDATE_DISABLED
