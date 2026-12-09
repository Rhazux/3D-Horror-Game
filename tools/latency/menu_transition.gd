extends Node
## Two menu activations while the first fade is still running.
var entries := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(observe)
	run.call_deferred()

func observe(n:Node) -> void:
	if n.scene_file_path == "res://scenes/main_menu.tscn":
		entries += 1

func run() -> void:
	var tree:=get_tree()
	for i in 12:await tree.process_frame
	var gs:=get_node("/root/GameState")
	gs.calibrated=true
	print("START MENU TRANSITION")
	gs.change_scene("res://scenes/main_menu.tscn")
	await tree.create_timer(.07).timeout
	gs.change_scene("res://scenes/main_menu.tscn")
	await tree.create_timer(2.4).timeout
	var ok:bool=entries==1 and tree.current_scene and tree.current_scene.scene_file_path=="res://scenes/main_menu.tscn"
	print("MENU TRANSITION entries ",entries," passed ",ok)
	tree.quit(0 if ok else 1)
