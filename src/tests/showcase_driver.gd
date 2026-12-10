extends Node
## Scripted atmosphere showcase for Movie Maker recordings (autoload via override.cfg).
## Usage: Odlozene-spisy.exe --write-movie D:/x/showcase.avi --fixed-fps 30 --resolution 1280x720
##        -- --data-dir=D:/x/data --showcase=N423-AAAAA-A
## Real game scenes, real lights, real audio mix; only the camera route is scripted.
const V3 := preload("res://scripts/cases/nc_gen_v3.gd")
var game: Node
var d: DreadAtmosphere
var code := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--showcase="): code = a.substr(11)
	if code == "":
		return
	_run.call_deferred()

func _wait(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout

func _look_at(p: Vector3) -> void:
	var pl: Node3D = game.player
	var flat := Vector3(p.x, pl.global_position.y, p.z)
	if flat.distance_to(pl.global_position) > 0.1:
		pl.look_at(flat, Vector3.UP)
	var eye: Vector3 = pl.head.global_position
	pl.head.rotation.x = clampf(atan2(p.y - eye.y, Vector2(p.x - eye.x, p.z - eye.z).length()), -1.2, 1.2)

func _stand(at: Vector3, target: Vector3) -> void:
	game.player.teleport(Transform3D(Basis.IDENTITY, Vector3(at.x, 0.05, at.z)))
	await get_tree().physics_frame
	_look_at(target)

func _run() -> void:
	await _wait(1.0)
	var nc: Dictionary = preload("res://scripts/cases/nc_generator.gd").from_code(code)
	CaseSession.pending_case = nc
	get_tree().change_scene_to_file("res://scenes/case_game.tscn")
	while true:
		await get_tree().process_frame
		game = get_tree().current_scene
		if game and game.get("_ready_done"):
			break
	# take the case file the way a player does, once the folder is open
	for i in 600:
		if game._intro.visible and not game._intro.get("_locked"):
			break
		await get_tree().process_frame
	await _wait(1.2)
	if game._intro.visible:
		game._intro._take()
	await _wait(1.0)
	d = game.dread
	d._next_event = 1e9                     # the route below decides what happens
	d.storm._next = 1e9
	game.player.set_flashlight(true)
	var rects: Dictionary = game.level.room_rects
	# 1. a faulty light in a dark room, crackling
	var f: Dictionary = {}
	for x: Dictionary in d._faulty:
		if not x.tube: continue
		f = x
		break
	if not f.is_empty():
		var lp: Vector3 = (f.node as Node3D).global_position
		var room: Rect2 = rects.get(f.key, Rect2(lp.x - 2, lp.z - 2, 4, 4))
		var spot := Vector3(room.get_center().x, 0, room.get_center().y)
		if spot.distance_to(Vector3(lp.x, 0, lp.z)) < 1.5: spot += Vector3(1.8, 0, 0)
		await _stand(spot, lp)
		await _wait(1.5)
		f.burst = 2.4
		f.crackle_rest = 0.0
		d._play("light")
		await _wait(4.5)
	# 2. lightning through a window, thunder after the delay
	var win := {}
	for w: Dictionary in d.storm.windows:
		if float(w.bottom) > 0.5 and d.storm._inside((w.centre as Vector3) - (w.outward as Vector3) * 2.4):
			win = w
			break
	if not win.is_empty():
		var c: Vector3 = win.centre
		var o: Vector3 = win.outward
		var side := o.cross(Vector3.UP)
		# beside the window, looking into the room where the flash will fall
		await _stand(c - o * 0.9 + side * 1.1, c - o * 5.0 - side * 0.6 + Vector3.DOWN * 0.6)
		game.player.set_flashlight(false)
		await _wait(2.5)
		d.storm.strike(1.0, win)
		await _wait(4.0)
		d.storm.strike(0.7, win)
		await _wait(5.0)
		game.player.set_flashlight(true)
	# 3. an iron bar topples and rings on the floor
	var bar: RigidBody3D = null
	for b in d._props:
		if b.get_meta("kind") == "bar": bar = b
	if bar:
		var bp := bar.global_position
		var away: Vector3 = bar.get_meta("away", Vector3.RIGHT)
		await _stand(bp + away * 4.2, bp + Vector3.DOWN * 0.2)
		await _wait(1.5)
		d._drop_prop(bar)
		await _wait(1.5)
		print("BAR after fall: ", bar.global_position)
		await _wait(3.5)
	# 4. footsteps behind a door, then a whisper further down
	var doors: Array = game.level.doors.values()
	if not doors.is_empty():
		var leaf: Node3D = doors[0]
		await _stand(leaf.global_position + leaf.global_transform.basis.z * 3.0, leaf.global_position + Vector3.UP)
		await _wait(1.0)
		await d._steps(leaf)
		await _wait(2.0)
		d._whisper_rest = 0
		await d._play("whisper")
		await _wait(1.5)
	# 5. silence, a slow walk with the torch, then a door slams close by
	var r: Rect2 = rects.values()[0]
	await _stand(Vector3(r.get_center().x, 0, r.get_center().y), Vector3(r.end.x, 1.4, r.end.y))
	for i in 90:
		game.player.global_position += -game.player.global_transform.basis.z * 0.025
		await get_tree().physics_frame
	d._scare_rest = 0
	d._scare()
	await _wait(4.0)
	get_tree().quit()
