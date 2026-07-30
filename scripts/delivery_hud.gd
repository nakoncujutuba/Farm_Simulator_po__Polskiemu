extends Control
class_name DeliveryHud

var state := "idle"
var elapsed := 0.0
var bonus := 0
var progress := 0.0
var language := "PL"
var countdown_remaining := 0.0


func set_values(new_state: String, new_elapsed: float, new_bonus: int, new_progress: float, countdown := 0.0) -> void:
	state = new_state
	elapsed = new_elapsed
	bonus = new_bonus
	progress = new_progress
	countdown_remaining = countdown
	visible = state != "idle"
	queue_redraw()


func _draw() -> void:
	if state == "idle":
		return
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.025, 0.04, 0.028, 0.88))
	var time_text := "%.1fs" % elapsed
	if state == "armed":
		time_text = "GOTOWY" if language == "PL" else "READY"
	elif state == "countdown":
		if countdown_remaining > 2.65:
			time_text = "3"
		elif countdown_remaining > 1.65:
			time_text = "2"
		elif countdown_remaining > 0.65:
			time_text = "1"
		else:
			time_text = "START!"
	draw_string(font, Vector2(14.0, 18.0), ("%s %s" % ["CZAS" if language == "PL" else "TIME", time_text]), HORIZONTAL_ALIGNMENT_LEFT, 190.0, 13, Color("#eedc96"))
	draw_string(font, Vector2(size.x * 0.5 - 55.0, 18.0), ("%s $%d" % ["PREMIA" if language == "PL" else "BONUS", bonus]), HORIZONTAL_ALIGNMENT_LEFT, 150.0, 13, Color("#eedc96"))
	draw_string(font, Vector2(size.x - 100.0, 18.0), "MAX 270s", HORIZONTAL_ALIGNMENT_LEFT, 90.0, 13, Color("#eedc96"))
	draw_rect(Rect2(10.0, 25.0, size.x - 20.0, 4.0), Color("#424641"))
	draw_rect(Rect2(10.0, 25.0, (size.x - 20.0) * clampf(progress, 0.0, 1.0), 4.0), Color("#7e6737"))
	var marker_x := 10.0 + (size.x - 20.0) * clampf(progress, 0.0, 1.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(marker_x - 4.0, 29.0), Vector2(marker_x + 4.0, 29.0), Vector2(marker_x, 35.0)
	]), Color("#4a3c23"))
