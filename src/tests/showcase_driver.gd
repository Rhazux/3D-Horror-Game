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
	if game._intro.visible: game._intro.hide()
	game.file.intro_seen = true
	game._resume()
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
		await _stand(lp + Vector3(2.6, 0, 1.4), lp)
		await _wait(1.5)
		f.burst = 2.4
		f.crackle_rest = 0.0
		d._play("light")
		await _wait(4.5)
	# 2. lightning through a window, thunder after the delay
	if not d.storm.windows.is_empty():
		var w: Dictionary = d.storm.windows[0]
		var c: Vector3 = w.centre
		await _stand(c - (w.outward as Vector3) * 2.8, c)
		game.player.set_flashlight(false)
		await _wait(2.0)
		d.storm.strike(1.0)
		await _wait(6.5)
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
		d._drop_prop()
		await _wait(4.5)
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
