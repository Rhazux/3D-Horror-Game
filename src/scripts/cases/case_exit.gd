extends StaticBody3D
## Venkovní dveře vestibulu – odchod z nemocnice (s potvrzením).

var game: Node


func get_prompt() -> String:
	return tr("exit.prompt")


func interact(_player: Node) -> void:
	if game:
		game.request_exit()
