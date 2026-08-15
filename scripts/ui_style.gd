extends RefCounted
class_name UiStyle


static func apply_gray_checkbox(checkbox: CheckBox) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#484848")
	normal.border_color = Color("#a6a6a6")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(6)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#5c5c5c")
	hover.border_color = Color("#d0d0d0")

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#6c6c6c")
	pressed.border_color = Color("#eeeeee")

	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color("#363636")
	disabled.border_color = Color("#787878")

	checkbox.add_theme_stylebox_override("normal", normal)
	checkbox.add_theme_stylebox_override("hover", hover)
	checkbox.add_theme_stylebox_override("hover_pressed", pressed)
	checkbox.add_theme_stylebox_override("pressed", pressed)
	checkbox.add_theme_stylebox_override("focus", hover)
	checkbox.add_theme_stylebox_override("disabled", disabled)
	checkbox.add_theme_color_override("font_color", Color("#f1f1f1"))
	checkbox.add_theme_color_override("font_hover_color", Color.WHITE)
	checkbox.add_theme_color_override("font_pressed_color", Color.WHITE)
	checkbox.add_theme_color_override("font_disabled_color", Color("#a0a0a0"))
