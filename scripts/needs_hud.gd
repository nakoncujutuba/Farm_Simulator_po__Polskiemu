extends Control
class_name NeedsHud

var happiness := 50.0
var drunkness := 100.0
var permille := 0.65
var inventory: Dictionary = {}
var selected := "wine"
var language := "PL"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func set_values(happy: float, drunk: float, per_mille: float, items: Dictionary, selected_type: String) -> void:
	happiness = happy
	drunkness = drunk
	permille = per_mille
	inventory = items
	selected = selected_type
	queue_redraw()


func _draw() -> void:
	var font := ThemeDB.fallback_font
	_draw_horizontal_bar(
		Vector2(0.0, 2.0), 118.0, happiness / 100.0, Color("#e5b23f"),
		"%s %.0f%%" % ["SzcśćE" if language == "PL" else "Happy", happiness]
	)
	_draw_horizontal_bar(
		Vector2(126.0, 2.0), 118.0, drunkness / 100.0, Color("#aa4184"),
		"%s %.0f%%" % ["NapitY" if language == "PL" else "Drunk", drunkness]
	)
	_draw_horizontal_bar(
		Vector2(252.0, 2.0), 118.0, permille / 10.0, Color("#5fb2d7"),
		"%.2f ‰" % permille
	)

	# Cały inwentarz alkoholu pozostaje w jednej linii pod wskaźnikami.
	var keys := ["wine", "vodka", "spirit", "spirit_wine", "moonshine"]
	var shorts := ["JaB", "WdK", "SpiR", "VnS", "BiM"]
	for index in range(keys.size()):
		var position := Vector2(index * 74.0, 48.0)
		var color := Color("#f0d477") if selected == keys[index] else Color.WHITE
		draw_string(
			font, position, "%s:%d" % [shorts[index], int(inventory.get(keys[index], 0))],
			HORIZONTAL_ALIGNMENT_CENTER, 70.0, 13, color
		)


func _draw_horizontal_bar(
	position: Vector2, width: float, ratio: float, color: Color, label: String
) -> void:
	var height := 20.0
	draw_rect(Rect2(position, Vector2(width, height)), Color(0.03, 0.04, 0.03, 0.92))
	var fill_width := (width - 4.0) * clampf(ratio, 0.0, 1.0)
	draw_rect(
		Rect2(position + Vector2(2.0, 2.0), Vector2(fill_width, height - 4.0)),
		color
	)
	draw_rect(Rect2(position, Vector2(width, height)), Color("#d2c38c"), false, 2.0)
	draw_string(
		ThemeDB.fallback_font, position + Vector2(0.0, 15.0), label,
		HORIZONTAL_ALIGNMENT_CENTER, width, 11, Color.WHITE
	)
