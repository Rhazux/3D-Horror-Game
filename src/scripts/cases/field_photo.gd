extends RefCounted
## Camera geometry never contributes to the verdict. Old photographs stay readable.
static func account(create:=false)->String:
	var p:=Career.load_profile()
	if p.get("photo_key","")!="":return p.photo_key
	if not create:return ""
	p.photo_key=Crypto.new().generate_random_bytes(16).hex_encode()
	return p.photo_key if Career.save_profile(p) else ""

static func capture(f,cam:Camera3D,room:String,profile:String)->Dictionary:
	var pos:=cam.global_position
	var q:=cam.global_basis.get_rotation_quaternion()
	var size:=cam.get_viewport().get_visible_rect().size
	return {"format":1,"code":f.c.code,"run":f.run_id,"profile":profile,
		"room":room,"position":[pos.x,pos.y,pos.z],"rotation":[q.x,q.y,q.z,q.w],
		"fov":cam.fov,"aspect":size.x/maxf(1.,size.y),"axis":int(cam.keep_aspect),
		"crop":"full","map":f.map_revision,"edition":f.survey.get("edition",2),
		"captured":Time.get_datetime_string_from_system(true),"elapsed":f.play_time}

static func belongs(shot:Dictionary,f,profile:String)->bool:
	if not shot.has("format"):return true
	return shot.format==1 and not profile.is_empty() and shot.get("profile","")==profile and shot.get("code","")==f.c.code and (shot.get("run","")==f.run_id or shot.get("run","") in f.inquiry.get("photo_ancestors",[]))

static func compatible(shot:Dictionary,view:Dictionary)->bool:
	if shot.get("format")!=1 or view.get("format")!=1:return false
	for k in ["profile","room","code","crop","map","edition","axis"]:
		if not view.has(k) or shot.get(k)!=view[k]:return false
	if shot.room=="" or shot.crop!="full":return false
	for k in ["aspect","fov"]:
		if not is_equal_approx(float(shot.get(k,-1)),float(view.get(k,-2))):return false
	return true

static func texture(shot:Dictionary)->Texture2D:
	var path:=preload("res://scripts/cases/scene_manifest.gd").photo_path(shot.get("file",""))
	if path.is_empty() or not FileAccess.file_exists(path):return null
	var pic:=Image.load_from_file(path)
	return ImageTexture.create_from_image(pic) if pic and not pic.is_empty() else null
