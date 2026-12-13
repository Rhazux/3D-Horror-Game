extends Node
## Only the isolated game window is moved on the hidden testing desktop.
func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	run.call_deferred()

func settle():
	for i in 28:
		await get_tree().process_frame

func report(stage):
	print("DISPLAY ",stage," ",DisplayServer.window_get_current_screen()," ",DisplayServer.window_get_position()," ",DisplayServer.window_get_size()," ",DisplayServer.window_get_mode()," ",DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS))

func fits(screen):
	return DisplayServer.window_get_position()==DisplayServer.screen_get_position(screen) and DisplayServer.window_get_size()==DisplayServer.screen_get_size(screen) and DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_BORDERLESS)

func run():
	var state=get_node("/root/GameState")
	await settle()
	var main:=DisplayServer.get_primary_screen()
	var count:=DisplayServer.get_screen_count()
	for n in count:
		print("SCREEN ",n," ",DisplayServer.screen_get_position(n)," ",DisplayServer.screen_get_size(n)," DPI ",DisplayServer.screen_get_dpi(n))
	var fail:=0
	state.fullscreen=true
	state.apply_settings()
	await settle()
	report("borderless")
	if not fits(main):fail+=1
	state.fullscreen=false
	state.window_resolution=Vector2i(1280,720)
	state.apply_settings()
	await settle()
	report("framed")
	if DisplayServer.window_get_size()!=Vector2i(1280,720):fail+=1
	if count>1:
		DisplayServer.window_set_current_screen((main+1)%count)
		await settle()
		report("secondary")
		if DisplayServer.window_get_current_screen()==main:fail+=1
	state.fullscreen=true
	state.apply_settings()
	await settle()
	report("return")
	if not fits(main):fail+=1
	print("DISPLAY END ",fail)
	state.quit_game()
