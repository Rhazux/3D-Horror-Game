extends Node
## Standalone autoload in an isolated unpacked copy; never add to shipped autoloads.
const Shop := preload("res://scripts/cases/field_shop.gd")
const Journal := preload("res://scripts/cases/case_journal.gd")
var errors := PackedStringArray()
var controls_checked := 0
var pages_checked := 0
var page

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_test.call_deferred()

func _test() -> void:
	if preload("res://scripts/autoload/data_dir.gd").is_default():
		get_tree().quit(4)
		return
	var root := Control.new()
	add_child(root)
	Shop.open(root, Callable(), Callable())
	page = root.get_node("EquipmentSkins")
	await get_tree().process_frame
	if page.INK != Journal.INK or page.PAPER != Journal.PAPER or page.RED != Journal.RED:
		errors.append("palette")
	var sheets := PackedStringArray()
	for node in page.paper.get_children():
		if node is TextureRect and node.texture and not node.texture.resource_path.is_empty():
			sheets.append(node.texture.resource_path.get_file())
	for expected in ["leather.png", "page_plain.png", "page_ruled.png"]:
		if not expected in sheets:errors.append("missing "+expected)
	for i in Shop.Style.IDS.size():
		page._pick(i)
		for j in Shop.Style.SKINS.size():
			page._choose(j)
			await _inspect("tool %d/%d"%[i,j])
			if j > 0:
				page.pending="pay"
				page._redraw(false)
				await _inspect("confirm %d/%d"%[i,j])
				page._dismiss()
				if not page.visible or page.pending!="":errors.append("cancel")
	page._tab(true)
	for i in Shop.Bench.EXTRA.size():
		page._pick(i)
		await _inspect("office %d"%i)
	page._dismiss()
	await get_tree().process_frame
	if root.has_node("EquipmentSkins"):errors.append("close")
	print("FOLIO ",pages_checked," layouts ",controls_checked," controls ",errors.size()," warnings")
	for reason in errors:print("FOLIO DETAIL ",reason)
	get_tree().quit(0 if errors.is_empty() else 1)

func _inspect(label:String) -> void:
	await get_tree().process_frame
	pages_checked+=1
	var bounds:=Rect2(Vector2.ZERO, Shop.DESIGN)
	var buttons:Array[Button]=[]
	for node in page.controls.get_children():
		if not node.is_visible_in_tree() or not (node is Button or node is Label):continue
		controls_checked+=1
		var r:Rect2=node.get_rect()
		if not bounds.encloses(r):errors.append(label+" outside "+node.text)
		if node is Button:
			if r.intersects(page.preview.get_rect()):errors.append(label+" preview "+node.text)
			for other in buttons:
				if r.intersects(other.get_rect()):errors.append(label+" overlapping "+node.text+" / "+other.text)
			buttons.append(node)
			var font:Font=node.get_theme_font("font")
			var measured:=font.get_string_size(node.text,HORIZONTAL_ALIGNMENT_LEFT,-1,node.get_theme_font_size("font")).x
			if measured>r.size.x:errors.append(label+" narrow "+node.text)
		elif node is Label:
			if node.autowrap_mode==TextServer.AUTOWRAP_OFF and node.get_combined_minimum_size().x>r.size.x+.5:
				errors.append(label+" label "+node.text)
