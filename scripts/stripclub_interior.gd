extends Control
class_name StripclubInterior

const DrunkFarmerScript := preload("res://scripts/farmer.gd")
const UiStyleScript := preload("res://scripts/ui_style.gd")

const VIEWPORT_SIZE := Vector2(1280.0, 720.0)
const FRAME_SIZE := Vector2i(203, 272)
const DANCER_CONTENT_SIZE := Vector2i(193, 258)
const FRAME_COUNT := 40
const FRAME_DURATION := 0.10
const PLAYER_Y := 606.0
const PLAYER_MIN_X := 315.0
const PLAYER_MAX_X := 1020.0
const PLAYER_SPEED := 118.0
const INSIDE_FARMER_SCALE := 2.145
const NORMAL_DANCER_POSITION := Vector2(902.0, 499.11)
const NORMAL_DANCER_SCALE := 0.9741395
const ZOOM_CENTER := Vector2(790.0, 360.0)
# Pełna komórka animacji zajmuje na zoomie 90% wysokości ekranu:
# po 5% wolnego miejsca nad głową i pod stopami.
const ZOOM_SCALE := 2.5783041

const BACKGROUND_PATH := "res://assets/stripclub/interior/background2.png"
const DANCE_TABLE_PATH := "res://assets/stripclub/interior/dance_table.png"
const FIRST_TABLE_PATH := "res://assets/stripclub/interior/first_table.png"
const DANCER_ROOT := "res://assets/stripclub/dancers/"

var game
var is_open := false
var interior_active := false
var visual_root: Node2D
var inside_farmer
var dancer: Sprite2D
var action_panel: ColorRect
var money_label: Label
var status_label: Label
var wine_button: Button
var slim_button: Button
var zoom_button: Button
var radio_button: Button
var exit_button: Button
var left_button: Button
var right_button: Button
var age_gate: Control
var age_gate_title: Label
var age_gate_warning: Label
var birth_date_label: Label
var birth_date_input: LineEdit
var adult_confirmation: CheckBox
var age_gate_error: Label
var age_gate_enter_button: Button
var age_gate_cancel_button: Button
var formatting_birth_date := false
var previous_birth_date_text := ""
var inside_left := false
var inside_right := false
var selected_character := "fat_girl_blonde"
var selected_outfit := "bra_panties"
var wine_levels := {"fat_girl_blonde": 0, "slim_girl_ginger": 0}
var zoom_unlocked := false
var zoomed := false
var current_row := -1
var current_frame := 0
var row_count := 1
var dance_clock := 0.0
var status_clock := 0.0
var rng := RandomNumberGenerator.new()


func configure(game_node) -> void:
	game = game_node


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 30
	rng.randomize()
	_build_scene()
	_build_controls()
	_build_age_gate()
	visible = false


func _build_scene() -> void:
	visual_root = Node2D.new()
	visual_root.name = "VisualRoot"
	add_child(visual_root)
	_add_layer("Background", BACKGROUND_PATH, 0)

	inside_farmer = DrunkFarmerScript.new()
	inside_farmer.name = "InsideFarmer"
	inside_farmer.z_index = 1
	inside_farmer.position = Vector2(620.0, PLAYER_Y)
	inside_farmer.scale = Vector2.ONE * INSIDE_FARMER_SCALE
	visual_root.add_child(inside_farmer)

	dancer = Sprite2D.new()
	dancer.name = "Dancer"
	dancer.z_index = 3
	dancer.region_enabled = true
	dancer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	dancer.position = NORMAL_DANCER_POSITION
	dancer.scale = Vector2.ONE * NORMAL_DANCER_SCALE
	visual_root.add_child(dancer)

	_add_layer("DanceTable", DANCE_TABLE_PATH, 2)
	_add_layer("FirstTable", FIRST_TABLE_PATH, 4)


func _add_layer(node_name: String, path: String, layer: int) -> void:
	var sprite := Sprite2D.new()
	sprite.name = node_name
	sprite.texture = load(path)
	sprite.position = VIEWPORT_SIZE * 0.5
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.z_index = layer
	visual_root.add_child(sprite)


func _build_controls() -> void:
	action_panel = ColorRect.new()
	action_panel.name = "ActionPanel"
	action_panel.position = Vector2(8.0, 62.0)
	action_panel.size = Vector2(278.0, 446.0)
	action_panel.color = Color(0.025, 0.018, 0.03, 0.86)
	action_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	action_panel.z_index = 20
	add_child(action_panel)

	money_label = Label.new()
	money_label.position = Vector2(22.0, 73.0)
	money_label.size = Vector2(250.0, 30.0)
	money_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	money_label.add_theme_font_size_override("font_size", 18)
	money_label.add_theme_color_override("font_color", Color("#8ee67f"))
	money_label.z_index = 21
	add_child(money_label)

	wine_button = _button(Vector2(22.0, 110.0), Vector2(250.0, 68.0))
	wine_button.pressed.connect(_buy_wine)
	slim_button = _button(Vector2(22.0, 187.0), Vector2(250.0, 62.0))
	slim_button.pressed.connect(_order_slim_girl)
	zoom_button = _button(Vector2(22.0, 258.0), Vector2(250.0, 62.0))
	zoom_button.pressed.connect(_buy_or_toggle_zoom)
	radio_button = _button(Vector2(22.0, 329.0), Vector2(250.0, 58.0))
	radio_button.pressed.connect(_toggle_radio)
	exit_button = _button(Vector2(22.0, 396.0), Vector2(250.0, 58.0))
	exit_button.pressed.connect(close_club)

	status_label = Label.new()
	status_label.position = Vector2(17.0, 464.0)
	status_label.size = Vector2(260.0, 34.0)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 14)
	status_label.add_theme_color_override("font_color", Color("#f0d477"))
	status_label.z_index = 21
	add_child(status_label)

	left_button = _button(Vector2(24.0, 626.0), Vector2(72.0, 70.0))
	left_button.text = "◀"
	left_button.button_down.connect(func(): inside_left = true)
	left_button.button_up.connect(func(): inside_left = false)
	right_button = _button(Vector2(102.0, 626.0), Vector2(72.0, 70.0))
	right_button.text = "▶"
	right_button.button_down.connect(func(): inside_right = true)
	right_button.button_up.connect(func(): inside_right = false)


func _build_age_gate() -> void:
	age_gate = ColorRect.new()
	age_gate.name = "AgeGate"
	age_gate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	age_gate.color = Color("#100c14")
	age_gate.mouse_filter = Control.MOUSE_FILTER_STOP
	age_gate.z_index = 100
	add_child(age_gate)

	var panel := Panel.new()
	panel.name = "AgeGatePanel"
	panel.position = Vector2(340.0, 92.0)
	panel.size = Vector2(600.0, 536.0)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	age_gate.add_child(panel)

	age_gate_title = Label.new()
	age_gate_title.position = Vector2(40.0, 34.0)
	age_gate_title.size = Vector2(520.0, 48.0)
	age_gate_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	age_gate_title.add_theme_font_size_override("font_size", 30)
	age_gate_title.add_theme_color_override("font_color", Color("#f0d477"))
	panel.add_child(age_gate_title)

	age_gate_warning = Label.new()
	age_gate_warning.position = Vector2(52.0, 92.0)
	age_gate_warning.size = Vector2(496.0, 72.0)
	age_gate_warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	age_gate_warning.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	age_gate_warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	age_gate_warning.add_theme_font_size_override("font_size", 18)
	panel.add_child(age_gate_warning)

	birth_date_label = Label.new()
	birth_date_label.position = Vector2(90.0, 184.0)
	birth_date_label.size = Vector2(420.0, 28.0)
	birth_date_label.add_theme_font_size_override("font_size", 17)
	panel.add_child(birth_date_label)

	birth_date_input = LineEdit.new()
	birth_date_input.name = "BirthDateInput"
	birth_date_input.position = Vector2(90.0, 220.0)
	birth_date_input.size = Vector2(420.0, 52.0)
	birth_date_input.max_length = 10
	birth_date_input.placeholder_text = "dd.mm.rrrr"
	birth_date_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	birth_date_input.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER_DECIMAL
	birth_date_input.add_theme_font_size_override("font_size", 22)
	birth_date_input.text_changed.connect(_format_birth_date)
	birth_date_input.text_submitted.connect(func(_text: String): _confirm_age_gate())
	panel.add_child(birth_date_input)

	adult_confirmation = CheckBox.new()
	adult_confirmation.name = "AdultConfirmation"
	adult_confirmation.position = Vector2(86.0, 292.0)
	adult_confirmation.size = Vector2(428.0, 58.0)
	adult_confirmation.add_theme_font_size_override("font_size", 17)
	UiStyleScript.apply_gray_checkbox(adult_confirmation)
	panel.add_child(adult_confirmation)

	age_gate_error = Label.new()
	age_gate_error.position = Vector2(58.0, 356.0)
	age_gate_error.size = Vector2(484.0, 48.0)
	age_gate_error.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	age_gate_error.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	age_gate_error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	age_gate_error.add_theme_font_size_override("font_size", 15)
	age_gate_error.add_theme_color_override("font_color", Color("#ff7b7b"))
	panel.add_child(age_gate_error)

	age_gate_enter_button = Button.new()
	age_gate_enter_button.name = "AgeGateEnter"
	age_gate_enter_button.position = Vector2(90.0, 420.0)
	age_gate_enter_button.size = Vector2(255.0, 70.0)
	age_gate_enter_button.add_theme_font_size_override("font_size", 18)
	age_gate_enter_button.pressed.connect(_confirm_age_gate)
	panel.add_child(age_gate_enter_button)

	age_gate_cancel_button = Button.new()
	age_gate_cancel_button.name = "AgeGateCancel"
	age_gate_cancel_button.position = Vector2(359.0, 420.0)
	age_gate_cancel_button.size = Vector2(151.0, 70.0)
	age_gate_cancel_button.add_theme_font_size_override("font_size", 18)
	age_gate_cancel_button.pressed.connect(close_club)
	panel.add_child(age_gate_cancel_button)
	age_gate.visible = false
	_refresh_age_gate_language()


func _button(position_value: Vector2, size_value: Vector2) -> Button:
	var button := Button.new()
	button.position = position_value
	button.size = size_value
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", 15)
	button.modulate = Color(1.0, 1.0, 1.0, 0.94)
	button.z_index = 21
	add_child(button)
	return button


func open_club() -> void:
	if is_open:
		return
	is_open = true
	interior_active = false
	visible = true
	_set_interior_visible(false)
	age_gate.visible = true
	previous_birth_date_text = ""
	birth_date_input.clear()
	adult_confirmation.button_pressed = false
	age_gate_error.text = ""
	birth_date_input.grab_focus()
	_refresh_age_gate_language()


func _format_birth_date(value: String) -> void:
	if formatting_birth_date:
		return
	# Pozwala skasować automatycznie dodaną kropkę i cofnąć się do
	# poprzedniej cyfry bez natychmiastowego przywracania separatora.
	var deleting_separator := (
		value.length() < previous_birth_date_text.length()
		and previous_birth_date_text.ends_with(".")
		and value == previous_birth_date_text.trim_suffix(".")
	)
	var raw_caret := birth_date_input.caret_column
	var digits := ""
	var digits_before_caret := 0
	for index in range(value.length()):
		var character := value.substr(index, 1)
		if character >= "0" and character <= "9":
			if index < raw_caret:
				digits_before_caret += 1
			if digits.length() < 8:
				digits += character
	var formatted := digits.substr(0, mini(2, digits.length()))
	if digits.length() > 2:
		formatted += "." + digits.substr(2, mini(2, digits.length() - 2))
	if digits.length() > 4:
		formatted += "." + digits.substr(4, mini(4, digits.length() - 4))
	if not deleting_separator:
		if digits.length() == 2:
			formatted += "."
		elif digits.length() == 4:
			formatted += "."
	var formatted_caret := mini(digits_before_caret, 8)
	if formatted_caret >= 2 and formatted.contains("."):
		formatted_caret += 1
	if formatted_caret >= 5 and formatted.count(".") >= 2:
		formatted_caret += 1
	formatting_birth_date = true
	if birth_date_input.text != formatted:
		birth_date_input.text = formatted
	birth_date_input.caret_column = mini(formatted_caret, formatted.length())
	formatting_birth_date = false
	previous_birth_date_text = formatted


func _confirm_age_gate() -> void:
	if not is_open or not age_gate.visible:
		return
	if not adult_confirmation.button_pressed:
		age_gate_error.text = _tr(
			"Zaznacz potwierdzenie ukończenia 18 lat.",
			"Confirm that you are at least 18 years old."
		)
		return
	var validation := _validate_birth_date(birth_date_input.text)
	if validation == 1:
		age_gate_error.text = _tr(
			"Podaj prawidłową datę w formacie dd.mm.rrrr.",
			"Enter a valid date in the dd.mm.yyyy format."
		)
		return
	if validation == 2:
		age_gate_error.text = _tr(
			"Wstęp jest dozwolony wyłącznie osobom, które ukończyły 18 lat.",
			"Entry is permitted only to people aged 18 or older."
		)
		return
	age_gate.visible = false
	birth_date_input.release_focus()
	_enter_club_interior()


func _validate_birth_date(value: String, today_override := {}) -> int:
	# 0 = osoba pełnoletnia, 1 = błędna data, 2 = osoba niepełnoletnia.
	if value.length() != 10 or value.substr(2, 1) != "." or value.substr(5, 1) != ".":
		return 1
	var day_text := value.substr(0, 2)
	var month_text := value.substr(3, 2)
	var year_text := value.substr(6, 4)
	if not day_text.is_valid_int() or not month_text.is_valid_int() or not year_text.is_valid_int():
		return 1
	var day := int(day_text)
	var month := int(month_text)
	var year := int(year_text)
	if year < 1900 or month < 1 or month > 12:
		return 1
	var days_in_month := 31
	if month == 2:
		days_in_month = 29 if _is_leap_year(year) else 28
	elif month == 4 or month == 6 or month == 9 or month == 11:
		days_in_month = 30
	if day < 1 or day > days_in_month:
		return 1
	var today: Dictionary = today_override
	if today.is_empty():
		today = Time.get_datetime_dict_from_system()
	var current_year := int(today.get("year", 0))
	var current_month := int(today.get("month", 0))
	var current_day := int(today.get("day", 0))
	if (
		year > current_year
		or (year == current_year and month > current_month)
		or (year == current_year and month == current_month and day > current_day)
	):
		return 1
	var age := current_year - year
	if month > current_month or (month == current_month and day > current_day):
		age -= 1
	return 0 if age >= 18 else 2


func _is_leap_year(year: int) -> bool:
	return year % 400 == 0 or (year % 4 == 0 and year % 100 != 0)


func _enter_club_interior() -> void:
	interior_active = true
	_set_interior_visible(true)
	inside_left = false
	inside_right = false
	selected_character = "fat_girl_blonde"
	selected_outfit = _outfit_for_level(int(wine_levels[selected_character]))
	inside_farmer.position = Vector2(620.0, PLAYER_Y)
	inside_farmer.force_on_foot_pose(DrunkFarmerScript.FarmerState.IDLE)
	inside_farmer.scale = Vector2.ONE * INSIDE_FARMER_SCALE
	zoomed = false
	_apply_zoom(false)
	_set_dancer_texture()
	if game != null and game.audio_manager != null:
		game.audio_manager.ensure_radio_on()
		if game.audio_manager.engine != null:
			game.audio_manager.engine.stop()
	_show_status(_tr("F lub Esc — wyjście", "F or Esc — exit"), 3.0)
	_refresh_controls()


func _set_interior_visible(value: bool) -> void:
	visual_root.visible = value
	for control in [
		action_panel, money_label, wine_button, slim_button, zoom_button,
		radio_button, exit_button, status_label, left_button, right_button
	]:
		control.visible = value


func close_club() -> void:
	if not is_open:
		return
	is_open = false
	interior_active = false
	visible = false
	age_gate.visible = false
	previous_birth_date_text = ""
	birth_date_input.clear()
	adult_confirmation.button_pressed = false
	age_gate_error.text = ""
	inside_left = false
	inside_right = false
	if game != null:
		game.f_was_down = Input.is_key_pressed(KEY_F)
		game.escape_was_down = Input.is_key_pressed(KEY_ESCAPE)


func update_interior(delta: float) -> void:
	if not is_open or not interior_active:
		return
	var direction := 0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or inside_right:
		direction += 1
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or inside_left:
		direction -= 1
	if direction != 0:
		inside_farmer.position.x = clampf(
			inside_farmer.position.x + direction * PLAYER_SPEED * delta,
			PLAYER_MIN_X, PLAYER_MAX_X
		)
		inside_farmer.set_facing(direction > 0)
		inside_farmer.set_state(DrunkFarmerScript.FarmerState.WALK)
	else:
		inside_farmer.set_state(DrunkFarmerScript.FarmerState.IDLE)
	inside_farmer.update_animation(delta)

	dance_clock += delta
	while dance_clock >= FRAME_DURATION:
		dance_clock -= FRAME_DURATION
		current_frame += 1
		if current_frame >= FRAME_COUNT:
			current_frame = 0
			_choose_next_row()
		_refresh_dancer_region()

	status_clock = maxf(0.0, status_clock - delta)
	if status_clock <= 0.0:
		status_label.text = ""
	_refresh_controls()


func _set_dancer_texture() -> void:
	var path := "%s%s_%s_dance.png" % [
		DANCER_ROOT, selected_character, selected_outfit
	]
	if not ResourceLoader.exists(path):
		_show_status(_tr("Brak assetu tancerki", "Missing dancer asset"), 4.0)
		return
	dancer.texture = load(path)
	row_count = maxi(1, int(dancer.texture.get_height() / FRAME_SIZE.y))
	current_frame = 0
	dance_clock = 0.0
	_choose_next_row()
	_refresh_dancer_region()


func _choose_next_row() -> void:
	var previous := current_row
	current_row = rng.randi_range(0, row_count - 1)
	if row_count > 1:
		while current_row == previous:
			current_row = rng.randi_range(0, row_count - 1)


func _refresh_dancer_region() -> void:
	if dancer.texture == null:
		return
	dancer.region_rect = Rect2(
		current_frame * FRAME_SIZE.x,
		current_row * FRAME_SIZE.y,
		FRAME_SIZE.x,
		FRAME_SIZE.y
	)


func _buy_wine() -> void:
	var level := int(wine_levels[selected_character])
	if level >= 2:
		_show_status(_tr("Dziewczyna wypiła już dwa wina", "She already had two wines"))
		return
	var price_dollars := 200 if selected_character == "fat_girl_blonde" else 400
	var price_cents := price_dollars * 100
	if game.money_cents < price_cents:
		_show_status(_tr("Za mało pieniędzy", "Not enough money"))
		return
	game.money_cents -= price_cents
	level += 1
	wine_levels[selected_character] = level
	selected_outfit = _outfit_for_level(level)
	_set_dancer_texture()
	_show_status(
		_tr("Kupiono wino za $%d" % price_dollars, "Wine bought for $%d" % price_dollars)
	)
	_refresh_controls()


func _order_slim_girl() -> void:
	if selected_character == "slim_girl_ginger":
		return
	if game.money_cents < 100000:
		_show_status(_tr("Za mało pieniędzy", "Not enough money"))
		return
	game.money_cents -= 100000
	selected_character = "slim_girl_ginger"
	selected_outfit = _outfit_for_level(int(wine_levels[selected_character]))
	_set_dancer_texture()
	_show_status(_tr("Chuda dziewczyna zamówiona", "Slim girl ordered"))
	_refresh_controls()


func _buy_or_toggle_zoom() -> void:
	if not zoom_unlocked:
		if game.money_cents < 20000:
			_show_status(_tr("Za mało pieniędzy", "Not enough money"))
			return
		game.money_cents -= 20000
		zoom_unlocked = true
		zoomed = true
		_show_status(_tr("Zoom odblokowany", "Zoom unlocked"))
	else:
		zoomed = not zoomed
	_apply_zoom(true)
	_refresh_controls()


func _apply_zoom(animated: bool) -> void:
	var target_scale := Vector2.ONE * (ZOOM_SCALE if zoomed else 1.0)
	var target_position := (
		ZOOM_CENTER - NORMAL_DANCER_POSITION * ZOOM_SCALE
		if zoomed else Vector2.ZERO
	)
	if not animated:
		visual_root.scale = target_scale
		visual_root.position = target_position
		return
	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(visual_root, "scale", target_scale, 0.24)
	tween.tween_property(visual_root, "position", target_position, 0.24)


func _toggle_radio() -> void:
	game.audio_manager.toggle_radio()
	_refresh_controls()


func _outfit_for_level(level: int) -> String:
	if level >= 2:
		return "naked"
	if level == 1:
		return "bra"
	return "bra_panties"


func _refresh_controls() -> void:
	if game == null:
		return
	var level := int(wine_levels[selected_character])
	var wine_price := 200 if selected_character == "fat_girl_blonde" else 400
	money_label.text = "%s: $%.2f" % [_tr("Pieniądze", "Money"), game.money_cents / 100.0]
	wine_button.text = (
		_tr("MAKS. 2 WINA", "MAX. 2 WINES")
		if level >= 2
		else _tr(
			"KUP WINO DZIEWCZYNIE\n$%d (%d/2)" % [wine_price, level],
			"BUY HER WINE\n$%d (%d/2)" % [wine_price, level]
		)
	)
	wine_button.disabled = level >= 2
	slim_button.text = (
		_tr("CHUDA ZAMÓWIONA", "SLIM GIRL ACTIVE")
		if selected_character == "slim_girl_ginger"
		else _tr("ZAMÓW CHUDĄ\n$1000", "ORDER SLIM GIRL\n$1000")
	)
	slim_button.disabled = selected_character == "slim_girl_ginger"
	zoom_button.text = (
		(_tr("ZOOM OUT", "ZOOM OUT") if zoomed else _tr("ZOOM IN", "ZOOM IN"))
		if zoom_unlocked else _tr("ZOOM NA BABKĘ\n$200", "DANCER ZOOM\n$200")
	)
	radio_button.text = (
		_tr("RADIO WŁ. [R]", "RADIO ON [R]")
		if game.audio_manager.radio_enabled
		else _tr("RADIO WYŁ. [R]", "RADIO OFF [R]")
	)
	exit_button.text = _tr("WYJDŹ [F / ESC]", "EXIT [F / ESC]")


func refresh_language() -> void:
	_refresh_controls()
	_refresh_age_gate_language()


func _refresh_age_gate_language() -> void:
	if age_gate_title == null:
		return
	age_gate_title.text = _tr("WERYFIKACJA WIEKU 18+", "AGE VERIFICATION 18+")
	age_gate_warning.text = _tr(
		"W klubie znajdują się treści erotyczne. Wstęp tylko dla osób pełnoletnich.",
		"This club contains erotic content. Adults only."
	)
	birth_date_label.text = _tr(
		"Data urodzenia (dd.mm.rrrr)", "Date of birth (dd.mm.yyyy)"
	)
	adult_confirmation.text = _tr(
		"Potwierdzam, że ukończyłem/am 18 lat",
		"I confirm that I am at least 18 years old"
	)
	age_gate_enter_button.text = _tr("WEJDŹ", "ENTER")
	age_gate_cancel_button.text = _tr("ANULUJ", "CANCEL")


func _show_status(message: String, duration := 2.4) -> void:
	status_label.text = message
	status_clock = duration


func _tr(polish: String, english: String) -> String:
	if game == null:
		return polish
	return game._tr(polish, english)


func _exit_tree() -> void:
	if dancer != null:
		dancer.texture = null
	if visual_root != null:
		for child in visual_root.get_children():
			if child is Sprite2D:
				child.texture = null
