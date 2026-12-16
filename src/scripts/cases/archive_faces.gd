extends RefCounted

const Directory:=preload("res://scripts/cases/nc_data_v3.gd")
const Sheet:=preload("res://assets/unit16/directory.png")
const ROLES:={"G":"person_14","O":"person_02","V":"victim_05","A":"person_12","B":"person_03","D":"person_09","R":"person_07","C":"person_04","P":"person_16","H":"person_15","L":"person_11"}
static var hidden:Texture2D
static var missing:Texture2D

static func face_id(full_name:String)->String:
	for person in Directory.PEOPLE:
		if person.name==full_name:return person.id
	for group in [["victim",Directory.VICTIMS],["staff",Directory.STAFF]]:
		for i in group[1].size():
			if group[1][i][0]==full_name:return "%s_%02d"%[group[0],i+1]
	return ""

static func card(id:String,identified:=true)->Dictionary:
	if not identified or id.is_empty():return {"name":"Unidentified","tile":-1,"stamp":"UNIDENTIFIED"}
	if id.begins_with("victim_"):
		return {"name":"Victim","tile":-1,"stamp":"UTAJENO" if TranslationServer.get_locale().begins_with("cs") else "CLASSIFIED"}
	for i in Directory.PEOPLE.size():
		if Directory.PEOPLE[i].id==id:return {"name":Directory.PEOPLE[i].name,"tile":i,"stamp":""}
	return {"name":"No photograph","tile":-1,"stamp":"NO PHOTO"}

static func portrait(id:String,identified:=true)->Texture2D:
	var display:=card(id,identified)
	var i:int=display.tile
	if i<0:
		var page:=Image.create(220,260,false,Image.FORMAT_RGBA8)
		page.fill(Color("#182321"))
		for y in range(5,260,8):page.fill_rect(Rect2i(0,y,220,1),Color("#283431"))
		return ImageTexture.create_from_image(page)
	var tile:=AtlasTexture.new()
	tile.atlas=Sheet
	var span:=Sheet.get_size()/Vector2(5,4)
	tile.region=Rect2(span*Vector2(i%5,i/5)+Vector2(7,5),span-Vector2(14,10))
	tile.filter_clip=true
	return tile

static func stamp(target:Control,id:String)->void:
	var title:String=card(id).stamp
	if title=="":return
	var mark:=Label.new()
	mark.text=title
	mark.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	mark.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	mark.mouse_filter=Control.MOUSE_FILTER_IGNORE
	mark.add_theme_font_override("font",preload("res://assets/fonts/LiberationMono-Regular.ttf"))
	mark.add_theme_color_override("font_color",Color("#ffac84"))
	var block:=StyleBoxFlat.new()
	block.bg_color=Color("#341e18")
	block.set_border_width_all(2)
	block.border_color=Color("#e99570")
	mark.add_theme_stylebox_override("normal",block)
	target.add_child(mark)
	var resize_mark:=func():
		var extent:=target.size
		var px:=clampi(int(extent.x*1.25/title.length()),9,21)
		mark.add_theme_font_size_override("font_size",px)
		mark.size=Vector2(extent.x*.94,px*1.7)
		mark.position=(extent-mark.size)*.5
		mark.pivot_offset=mark.size*.5
		mark.rotation=-.1
	target.resized.connect(resize_mark)
	resize_mark.call()
