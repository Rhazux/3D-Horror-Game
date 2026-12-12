extends Control
## Reference sketches in the casebook; the letters remain legible without colour.
const INK := Color("#253b48")
var code: String

func _init(characteristic := "") -> void:
	code = characteristic
	custom_minimum_size = Vector2(38, 38)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var r := Rect2(1,1,35,35)
	draw_rect(r, Color("#efe6ce"))
	draw_rect(r, Color("#80765f"), false, 1)
	match code:
		"A": # Two cuts in a metal edge.
			draw_polyline(PackedVector2Array([Vector2(5,15),Vector2(11,15),Vector2(14,22),Vector2(16,15),Vector2(21,15),Vector2(24,22),Vector2(26,15),Vector2(33,15)]), INK, 2, true)
		"B": # Three twisted plies.
			for strand in 3:
				var points := PackedVector2Array()
				for x in range(5,33):
					points.append(Vector2(x,19+sin(x*.36+strand*TAU/3.)*4))
				draw_polyline(points, Color("#825b37"), 1.5, true)
		"C": # Forked wool fibres.
			for y in [12,19,26]:
				draw_polyline(PackedVector2Array([Vector2(5,y+2),Vector2(13,y-2),Vector2(23,y+1),Vector2(32,y-4)]), INK, 1.6, true)
				draw_line(Vector2(15,y-1),Vector2(21,y-6),INK,1,true)
		"D": # Two pieces of tape with slanted ends.
			for y in [11,19]:
				draw_colored_polygon(PackedVector2Array([Vector2(6,y),Vector2(32,y),Vector2(25,y+7),Vector2(6,y+7)]), Color("#906b44"))
		"E": # Violet copying pencil and its carbon line.
			draw_line(Vector2(7,25),Vector2(27,8),Color("#704b79"),4,true)
			draw_line(Vector2(6,29),Vector2(22,29),Color("#704b79"),2,true)
			draw_line(Vector2(9,32),Vector2(25,32),Color("#9c859e"),1,true)
		"F": # Diagonally clipped paper corner.
			draw_polyline(PackedVector2Array([Vector2(9,6),Vector2(23,6),Vector2(30,13),Vector2(30,32),Vector2(9,32),Vector2(9,6)]), INK, 1.8, true)
			draw_line(Vector2(13,20),Vector2(26,20),INK,1,true)
			draw_line(Vector2(13,25),Vector2(23,25),INK,1,true)
