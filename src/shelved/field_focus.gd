extends Node

# Clear latched movement and mouse buttons when the player switches applications.
# The scene and its inspection bookmark stay alive while the window is inactive.
func _ready() -> void:
	get_window().focus_exited.connect(release_controls)

func release_controls() -> void:
	for action in ["move_forward","move_back","move_left","move_right","sprint","interact","flashlight","planning_board","journal"]:
		if InputMap.has_action(action) and Input.is_action_pressed(action):
			Input.action_release(action)
	var office=get_parent()
	office.swallow_board_release=false
	if is_instance_valid(office.player):
		office.player.velocity=Vector3.ZERO
