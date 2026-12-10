extends Node
## Visual door review: for every door on the four addresses a sheet of six views –
## both sides head-on (closed), both sides close and oblique at the frame head (closed),
## and both sides oblique with the leaf open. A lamp rides with the camera so frames,
## joints and stops are readable. -- --out=DIR [--maps=0,1] [--only=name]
const V3 := preload("res://scripts/cases/nc_gen_v3.gd")
var out := "/tmp/door_shots"
var only := ""
var looks := []      # extra camera shots: --look=x,y,z,tx,ty,tz (repeatable)

func _ready() -> void:
	var maps := [0, 1, 2, 3]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--only="): only = a.substr(7)
		if a.begins_with("--look="): looks.append(Array(a.substr(7).split(",")).map(func(x): return float(x)))
		if a.begins_with("--maps="): maps = Array(a.substr(7).split(",")).map(func(x): return int(x))
	DirAccess.make_dir_recursive_absolute(out)
	GameState.calibrated = true
	GameState.gi = false
	GameState.reflections = false
	await get_tree().process_frame
	for map in maps:
		var c: Dictionary = V3.generate_new(map, [0, 1, 2, 3][map], 5150 + map)
		CaseSession.pending_case = c
		var game: Node = load("res://scenes/case_game.tscn").instantiate()
		get_tree().root.add_child(game)
		while not game._ready_done: await get_tree().create_timer(0.3).timeout
		await get_tree().create_timer(1.0).timeout
		if game._intro.visible: game._intro.hide()
		game.dread.set_process(false)
		game.dread.storm.set_process(false)
		for cl in game.find_children("*", "CanvasLayer", true, false): (cl as CanvasLayer).visible = false
		var env: Environment = game.level.env
		env.volumetric_fog_enabled = false
		env.fog_enabled = false
		env.ambient_light_energy = 0.9
		var cam := Camera3D.new()
		cam.fov = 62.0
		cam.near = 0.03
		game.add_child(cam)
		cam.current = true
		var lamp := OmniLight3D.new()
		lamp.omni_range = 7.0
		lamp.light_energy = 1.6
		lamp.shadow_enabled = true
		cam.add_child(lamp)
		lamp.position = Vector3(0.25, 0.35, 0.1)
		var doors: Array = game.level.find_children("*", "HingedDoor", true, false)
		for d: HingedDoor in doors:
			d.set_open(false, 100.0, false)
		await get_tree().create_timer(0.3).timeout
		var li := 0
		for lk: Array in looks:
			var im: Image = await _shot(cam, Vector3(lk[0], lk[1], lk[2]), Vector3(lk[3], lk[4], lk[5]))
			im.save_jpg(out.path_join("map%d_look_%d.jpg" % [map, li]))
			li += 1
		for d: HingedDoor in doors:
			if only != "" and not _wanted(str(d.name)): continue
			await _sheet(map, d, cam)
		if only == "" or _wanted("entrances"):
			await _entrances(map, game, cam)
		if only == "" or _wanted("windows"):
			await _windows(map, game, cam)
		game.queue_free()
		await get_tree().create_timer(0.5).timeout
	get_tree().quit()

func _wanted(name: String) -> bool:
	for part in only.split(","):
		if part != "" and name.contains(part): return true
	return false

func _shot(cam: Camera3D, from: Vector3, at: Vector3) -> Image:
	cam.global_position = from
	cam.look_at(at, Vector3.UP)
	for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.resize(480, 270, Image.INTERPOLATE_BILINEAR)
	return img

func _sheet(map: int, d: HingedDoor, cam: Camera3D) -> void:
	var w := d.slab().x
	var h := d.slab().y
	var tf := d.global_transform
	var mid := tf * Vector3(w * 0.5, 1.2, 0)
	var nz := (tf.basis * Vector3(0, 0, 1)).normalized()
	var nx := (tf.basis * Vector3(1, 0, 0)).normalized()
	var imgs := []
	d._pivot.rotation.y = 0.0
	d._set_axis(0.0)
	for side in [1.0, -1.0]:
		imgs.append(await _shot(cam, mid + nz * side * 2.1 + Vector3.UP * 0.25, mid))
	# close and oblique at the head: hinge corner from one side, latch corner from the other
	var hinge_top := tf * Vector3(0, h, 0)
	var latch_top := tf * Vector3(w, h, 0)
	imgs.append(await _shot(cam, hinge_top + nz * 0.75 + nx * 0.55 - Vector3.UP * 0.55, hinge_top))
	imgs.append(await _shot(cam, latch_top - nz * 0.75 - nx * 0.55 - Vector3.UP * 0.55, latch_top))
	# open: both sides, oblique
	var ang: float = d.open_angle
	d._set_axis(ang)
	d._pivot.rotation.y = deg_to_rad(ang)
	var open_side := -signf(ang)   # positive angle swings the leaf to -Z
	imgs.append(await _shot(cam, mid + nz * open_side * 1.9 + nx * 0.9 + Vector3.UP * 0.2, tf * Vector3(0, 1.1, 0)))
	imgs.append(await _shot(cam, mid - nz * open_side * 1.6 - nx * 0.2 + Vector3.UP * 0.3, tf * Vector3(0.1, 1.2, 0)))
	d._pivot.rotation.y = 0.0
	d._set_axis(0.0)
	var sheet := Image.create(480 * 3, 270 * 2, false, Image.FORMAT_RGB8)
	for i in imgs.size():
		var im: Image = imgs[i]
		im.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(im, Rect2i(0, 0, 480, 270), Vector2i((i % 3) * 480, (i / 3) * 270))
	sheet.save_jpg(out.path_join("map%d_%s.jpg" % [map, d.name]), 0.85)
	print("SHEET map%d %s" % [map, d.name])


func _pair_sheet(path: String, imgs: Array) -> void:
	var rows := int(ceil(imgs.size() / 3.0))
	var sheet := Image.create(480 * 3, 270 * rows, false, Image.FORMAT_RGB8)
	for i in imgs.size():
		var im: Image = imgs[i]
		im.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(im, Rect2i(0, 0, 480, 270), Vector2i((i % 3) * 480, (i / 3) * 270))
	sheet.save_jpg(path, 0.85)


## Fixed entrance leaves and the sliding entrance: both faces, head-on and at the head joint.
func _entrances(map: int, game: Node, cam: Camera3D) -> void:
	var targets := []
	for n in game.level.find_children("VchodZvenku", "Node3D", true, false):
		targets.append([n, 1.296, 2.281])
	for n in game.level.find_children("*", "ExitDoor", true, false):
		targets.append([n, 0.0, 2.6])
	var k := 0
	for t: Array in targets:
		var node: Node3D = t[0]
		var tf := node.global_transform
		var w: float = t[1]
		var mid := tf * Vector3(w * 0.5, 1.2, 0)
		var nz := (tf.basis * Vector3(0, 0, 1)).normalized()
		var nx := (tf.basis * Vector3(1, 0, 0)).normalized()
		var imgs := []
		for side in [1.0, -1.0]:
			imgs.append(await _shot(cam, mid + nz * side * 2.2 + Vector3.UP * 0.2, mid))
		var top := tf * Vector3(w, t[2], 0)
		var top0 := tf * Vector3(0 if w > 0 else -0.65, t[2], 0)
		imgs.append(await _shot(cam, top + nz * 0.7 - nx * 0.5 - Vector3.UP * 0.5, top))
		imgs.append(await _shot(cam, top0 - nz * 0.7 + nx * 0.5 - Vector3.UP * 0.5, top0))
		imgs.append(await _shot(cam, mid + nz * 1.2 + nx * 1.4, mid))
		imgs.append(await _shot(cam, mid - nz * 1.2 - nx * 1.4, mid))
		_pair_sheet(out.path_join("map%d_entrance_%d.jpg" % [map, k]), imgs)
		print("SHEET map%d entrance %d" % [map, k])
		k += 1


## Every window found by the storm: inside head-on, and close at the top and bottom corners.
func _windows(map: int, game: Node, cam: Camera3D) -> void:
	var imgs := []
	var k := 0
	var wins: Array = game.dread.storm.windows
	for i in wins.size():
		var win: Dictionary = wins[i]
		var c: Vector3 = win.centre
		var o: Vector3 = win.outward
		var right := (win.basis as Basis).x.normalized()
		var hw: float = win.width * 0.5
		var hh: float = win.height * 0.5
		imgs.append(await _shot(cam, c - o * 1.8 + Vector3.UP * 0.1, c))
		var corner := c + right * hw + Vector3.UP * hh
		imgs.append(await _shot(cam, corner - o * 0.6 - right * 0.5 - Vector3.UP * 0.4, corner))
		var low := c - right * hw - Vector3.UP * hh
		imgs.append(await _shot(cam, low - o * 0.6 + right * 0.5 + Vector3.UP * 0.4, low))
		if imgs.size() >= 6 or i == wins.size() - 1:
			_pair_sheet(out.path_join("map%d_windows_%d.jpg" % [map, k]), imgs)
			print("SHEET map%d windows %d" % [map, k])
			imgs = []
			k += 1
