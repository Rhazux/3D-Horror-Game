extends SceneTree
func _initialize(): run.call_deferred()

func run():
	var career = load("res://scripts/cases/career.gd")
	if "--restart" in OS.get_cmdline_user_args():
		var restored: Dictionary = career.load_profile()
		if career.credits(restored) != 25 or career.deck_packed(restored) or restored.issued_tool != "print":
			quit(3)
			return
		print("RESTART PASS item, cost, packing and tool")
	else:
		if career.purchase_deck():
			quit(2)
			return
		var initial: Dictionary = career.load_profile()
		initial.xp = 75
		if not career.save_profile(initial) or not career.purchase_deck() or not career.purchase_deck():
			quit(2)
			return
		var p: Dictionary = career.load_profile()
		if career.credits(p) != 25 or not career.deck_packed(p):
			quit(2)
			return
		p.issued_tool = "print"
		p.pack_deck = false
		if not career.save_profile(p):
			quit(2)
			return
		print("PURCHASE PASS zero credit, double click, single debit, pack and stow")
	quit()
