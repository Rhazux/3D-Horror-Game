"""Generate a separate, untimed N113 evidence-opening check from the field route."""
from pathlib import Path
import sys


CHECK = r'''
# Acquisition can straddle two physics ticks. Observe the actual transition
# inside each input window, then wait for the book tween and the final draw.
const FINDS = {1371:"serizeni", 1588:"trait_E", 3042:"zaznam_mista"}
var injected := {}
var shots := {}

func fail(reason: String):
	active = false
	print("CHECK_OPEN FAIL tick=", count, " ", reason)
	get_tree().quit(1)

func menu_open() -> bool:
	return game.pause.is_open or game.pause._root.is_visible_in_tree()

func on_disk() -> Array:
	# Live generation only. Never force a save or fall back to .prev.
	var cf = load("res://scripts/cases/case_file.gd")
	var saved: Dictionary = cf._slot(cf.save_path())
	return saved.found if saved.get("case", {}).get("code") == code else []

func _process(_dt: float):
	if not active: return
	if menu_open(): return fail("pause menu leaked")
	for mark in FINDS:
		if count < mark-10 or count > mark+58 or shots.has(mark): continue
		var id: String = FINDS[mark]
		if not game.file.has(id): continue
		var book = game.desk
		var deck = game._player_ui
		var listening: bool = game.pause.is_processing_unhandled_input()
		if game.item_transition:
			if listening or book.visible or deck.visible: return fail("unguarded transition "+id)
			if not injected.has(mark):
				for down in [true, false]:
					var ev := InputEventAction.new()
					ev.action = "pause"
					ev.pressed = down
					get_viewport().push_input(ev, true)
					if menu_open(): return fail("pause during lift "+id)
				injected[mark] = count
				print("CHECK_OPEN PAUSE_BLOCKED ", id, " tick=", count)
			return
		if not injected.has(mark) or count < mark+34: continue
		if not listening or not get_tree().paused or actor.controls_enabled or game.file.unread.has(id):
			return fail("input or read state "+id)
		if mark == 3042:
			if book.visible or not deck.is_visible_in_tree() or deck._decks.is_empty(): return fail("AP-2 visibility")
			var data = deck._decks[0]
			if data.get("id") != id or not data.ui.clock.is_visible_in_tree() or data.ui.clock.text.is_empty():
				return fail("AP-2 track")
		else:
			if deck.visible or not book.is_visible_in_tree() or not book._book.is_visible_in_tree():
				return fail("book visibility "+id)
			if not book._opened or book._tab != "dukazy" or book._sel != id or book._drawn_page != book._page_key():
				return fail("wrong page "+id)
			if book._dirty or absf(book.carrier.position.y) > 0.01: return
		if id not in on_disk(): return fail("not saved while open "+id)
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		var name_png := "%d-%s.png" % [mark, id]
		if image == null or image.get_size() != Vector2i(1920,1080) or image.save_png(out.path_join(name_png)) != OK:
			return fail("capture "+name_png)
		shots[mark] = count
		print("CHECK_OPEN SHOWN ", name_png, " tick=", count)
		return

func finish():
	await get_tree().physics_frame
	if shots.size() != FINDS.size() or injected.size() != FINDS.size(): return fail("missing probe "+str(shots))
	if menu_open() or game.desk.visible or game._player_ui.visible or get_tree().paused or not actor.controls_enabled:
		return fail("did not return to field")
	var found := on_disk()
	if found != ["uvod"] + FINDS.values(): return fail("disk "+str(found))
	print("CHECK_OPEN PASS ", code, " pause=", injected, " captures=", shots, " disk=", found)
	gs.quit_game()
'''


def generate(p):
    source = Path(__file__).resolve().parents[1] / "frame_stability" / "routes_154.gd"
    if p.resolve() == source.resolve():
        raise ValueError("Choose a separate output driver")
    route, marker, _ = source.read_text(encoding="utf-8-sig").partition("var composition :=")
    if not marker or route.count("assert(track.size() == 7800)") != 1 or route.count("func go():") != 1:
        raise ValueError("Unexpected route structure")
    route = route.replace("func go():", '''func go():
	var path: String = load("res://scripts/cases/case_file.gd").save_path()
	if code != "N113-AAA8T-A" or path.begins_with("user://") or FileAccess.file_exists(path):
		return fail("use N113-AAA8T-A and a fresh absolute --data-dir")''')
    route = route.replace("assert(track.size() == 7800)", 'if track.size() != 7800: return fail("walk.json")')
    p.write_text(route + CHECK, encoding="utf-8", newline="\n")
    return p


if __name__ == "__main__":
    generate(Path(sys.argv[1]))
