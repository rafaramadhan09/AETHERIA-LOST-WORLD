extends Control
class_name AetheriaActionGlyph

@export var glyph_name := "attack"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	var ink := Color("#f4f7ff")
	var glow := Color("#8deaff")
	var c := size * 0.5
	match glyph_name:
		"attack":
			draw_line(c + Vector2(-12, 13), c + Vector2(11, -11), ink, 4.0, true)
			draw_line(c + Vector2(7, -15), c + Vector2(15, -7), glow, 3.0, true)
			draw_line(c + Vector2(-16, 7), c + Vector2(-7, 16), ink, 3.0, true)
			draw_line(c + Vector2(-7, 16), c + Vector2(-2, 11), ink, 3.0, true)
		"switch":
			draw_line(c + Vector2(-15, -7), c + Vector2(13, -7), ink, 3.0, true)
			draw_line(c + Vector2(7, -13), c + Vector2(14, -7), glow, 3.0, true)
			draw_line(c + Vector2(14, -7), c + Vector2(7, -1), glow, 3.0, true)
			draw_line(c + Vector2(15, 8), c + Vector2(-13, 8), ink, 3.0, true)
			draw_line(c + Vector2(-7, 2), c + Vector2(-14, 8), glow, 3.0, true)
			draw_line(c + Vector2(-14, 8), c + Vector2(-7, 14), glow, 3.0, true)
		"skill":
			draw_arc(c, 11.0, 0.0, TAU, 32, glow, 2.5, true)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -18), c + Vector2(5, -4), c + Vector2(18, 0), c + Vector2(5, 5), c + Vector2(0, 18), c + Vector2(-5, 5), c + Vector2(-18, 0), c + Vector2(-5, -4)]), ink)
			draw_circle(c, 3.0, Color("#4f8bb0"))
		"dodge":
			draw_arc(c + Vector2(-2, 0), 11.0, -0.7, 4.8, 32, ink, 3.0, true)
			draw_line(c + Vector2(7, -13), c + Vector2(16, -10), glow, 3.0, true)
			draw_line(c + Vector2(16, -10), c + Vector2(11, -2), glow, 3.0, true)
			draw_line(c + Vector2(-12, 8), c + Vector2(12, 8), ink, 2.5, true)
		"jump":
			draw_line(c + Vector2(0, 15), c + Vector2(0, -14), ink, 4.0, true)
			draw_line(c + Vector2(0, -14), c + Vector2(-10, -3), glow, 3.5, true)
			draw_line(c + Vector2(0, -14), c + Vector2(10, -3), glow, 3.5, true)
			draw_line(c + Vector2(-12, 17), c + Vector2(12, 17), ink, 2.5, true)
		"interact":
			draw_rect(Rect2(c + Vector2(-15, -11), Vector2(30, 22)), ink, false, 2.8)
			draw_line(c + Vector2(-7, 11), c + Vector2(-12, 17), glow, 2.8, true)
			draw_line(c + Vector2(-12, 17), c + Vector2(-1, 11), glow, 2.8, true)
			draw_line(c + Vector2(-8, -3), c + Vector2(8, -3), ink, 2.0, true)
			draw_line(c + Vector2(-8, 4), c + Vector2(4, 4), ink, 2.0, true)
