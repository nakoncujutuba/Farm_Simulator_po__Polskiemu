extends Control

var game
var touch_capable := false
var left_button: Button
var right_button: Button
var jump_button: Button
var crouch_button: Button
var drink_button: Button
var radio_button: Button
var cargo_button: Button
var action_button: Button
var couple_button: Button
var rope_button: Button
var shop_button: Button


func configure(game_node) -> void:
	game = game_node


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Sterowanie pozostaje widoczne również na PC. Dzięki temu układ wersji
	# Windows i telefonu jest identyczny, a grę można obsłużyć myszą.
	touch_capable = true

	jump_button = _add_hold_button("▲", Vector2(24, 548), "_touch_jump")
	crouch_button = _add_hold_button("▼", Vector2(102, 548), "_touch_crouch")
	left_button = _add_hold_button("◀", Vector2(24, 626), "_touch_left")
	right_button = _add_hold_button("▶", Vector2(102, 626), "_touch_right")

	drink_button = _add_action_button("P", Vector2(1090, 470), "_touch_drink")
	radio_button = _add_action_button("R", Vector2(1170, 470), "_touch_radio")
	rope_button = _add_action_button("K", Vector2(1090, 548), "_touch_rope")
	couple_button = _add_action_button("O", Vector2(1170, 548), "_touch_couple")
	shop_button = _add_action_button("F", Vector2(1010, 626), "_touch_shop")
	shop_button.z_index = 2
	cargo_button = _add_action_button("L", Vector2(1090, 626), "_touch_cargo")
	action_button = _add_action_button("E", Vector2(1170, 626), "_touch_enter_exit")
	visible = false


func _process(_delta: float) -> void:
	if game == null or drink_button == null:
		return
	var gameplay_visible: bool = (
		touch_capable
		and game.main_menu != null and not game.main_menu.visible
		and game.shop_ui != null and not game.shop_ui.visible
		and (game.stripclub == null or not game.stripclub.is_open)
		and not game.celebration_active
		and not game.is_baba_dialogue_active()
	)
	visible = gameplay_visible
	if not visible:
		_release_holds()
		return

	var polish: bool = game.language == "PL"
	var must_drink: bool = game.player_in_tractor and game.alcohol.drunkness <= 0.01
	var blink: bool = must_drink and int(Time.get_ticks_msec() / 330) % 2 == 0
	drink_button.text = (
		("PIJ!\nP" if polish else "DRINK!\nP")
		if must_drink else ("PIJ\nP" if polish else "DRINK\nP")
	)
	drink_button.modulate = Color(1.0, 0.72, 0.72, 1.0) if blink else Color(1,1,1,0.88)
	radio_button.text = (
		("RADIO WŁ.\nR" if polish else "RADIO ON\nR")
		if game.audio_manager.radio_enabled
		else ("RADIO WYŁ.\nR" if polish else "RADIO OFF\nR")
	)
	cargo_button.text = "ŁADUNEK\nL" if polish else "CARGO\nL"
	action_button.text = "POJAZD\nE" if polish else "VEHICLE\nE"
	couple_button.text = (
		"PODCZEP!\nO" if game._can_attach_detached_trailer()
		else ("PRZYCZEPA\nO" if polish else "TRAILER\nO")
	)
	rope_button.text = (
		("LINA DŁ.\nK" if polish else "LONG ROPE\nK")
		if game.long_rope_enabled
		else ("LINA\nK" if polish else "ROPE\nK")
	)
	jump_button.text = (
		("HAMULEC\n▲" if polish else "BRAKE\n▲")
		if game.player_in_tractor
		else ("SKOK\n▲" if polish else "JUMP\n▲")
	)
	crouch_button.visible = not game.player_in_tractor
	crouch_button.text = "KUCNIJ\n▼" if polish else "CROUCH\n▼"

	var club_ready: bool = game._near_stripclub()
	var shop_ready: bool = club_ready or game._is_in_farm_shop_range() or game._near_roadside_shop()
	shop_button.visible = shop_ready
	shop_button.text = (
		("WEJDŹ\nF" if polish else "ENTER\nF")
		if club_ready else ("SKLEP\nF" if polish else "SHOP\nF")
	)
	var shop_blink := shop_ready and int(Time.get_ticks_msec() / 360) % 2 == 0
	shop_button.modulate = (
		Color(1.0, 0.78, 0.25, 1.0) if shop_blink else Color(1, 1, 1, 0.88)
	)


func _release_holds() -> void:
	if game == null:
		return
	game._touch_left = false
	game._touch_right = false
	game._touch_jump = false
	game._touch_crouch = false


func _styled_button(label_text: String, position_value: Vector2, size_value := Vector2(72,70)) -> Button:
	var button := Button.new()
	button.text = label_text
	button.position = position_value
	button.size = size_value
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", 13)
	button.modulate = Color(1,1,1,0.88)
	add_child(button)
	return button


func _add_hold_button(label_text: String, position_value: Vector2, property_name: String) -> Button:
	var button := _styled_button(label_text, position_value)
	button.button_down.connect(func(): game.set(property_name, true))
	button.button_up.connect(func(): game.set(property_name, false))
	return button


func _add_action_button(
	label_text: String,
	position_value: Vector2,
	method_name: String,
	size_value := Vector2(72,70)
) -> Button:
	var button := _styled_button(label_text, position_value, size_value)
	button.pressed.connect(func(): game.call(method_name))
	return button
