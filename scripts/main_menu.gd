extends Control

const Catalog := preload("res://scripts/vehicle_catalog.gd")
const MENU_BACKGROUND_PATH := "res://assets/ui/menu/menu_background.png"
const SPLASH_PATH := "res://assets/ui/menu/splash.png"
const SPLASH_HOLD_SECONDS := 2.6
const SPLASH_FADE_SECONDS := 0.45

var game
var menu_background: TextureRect
var splash_overlay: TextureRect
var splash_clock := SPLASH_HOLD_SECONDS
var title: Label
var subtitle: Label
var status: Label
var hint: Label
var age_warning_label: Label
var start_button: Button
var language_button: Button
var language_eng_button: Button
var button_box: VBoxContainer
var unlock_input: LineEdit
var screen := "main"
var escape_was_down := false
var menu_started := false


func configure(game_node) -> void:
	game = game_node


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	menu_background = TextureRect.new()
	menu_background.name = "MenuBackground"
	menu_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_background.texture = load(MENU_BACKGROUND_PATH)
	menu_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	menu_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	menu_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(menu_background)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.027, 0.02, 0.46)
	add_child(shade)

	var panel := ColorRect.new()
	panel.position = Vector2(355.0, 54.0)
	panel.size = Vector2(570.0, 612.0)
	panel.color = Color(0.04, 0.06, 0.04, 0.93)
	add_child(panel)
	var border := StyleBoxFlat.new()
	border.bg_color = Color("#0a0d0a")
	border.border_color = Color("#ae8935")
	border.set_border_width_all(6)
	border.corner_radius_top_left = 3
	border.corner_radius_top_right = 3
	border.corner_radius_bottom_left = 3
	border.corner_radius_bottom_right = 3
	panel.add_theme_stylebox_override("panel", border)

	title = Label.new()
	title.position = Vector2(390.0, 76.0)
	title.size = Vector2(500.0, 62.0)
	title.text = "TRACTOR FARM"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color("#f1c750"))
	title.add_theme_color_override("font_shadow_color", Color("#422e15"))
	title.add_theme_constant_override("shadow_offset_x", 4)
	title.add_theme_constant_override("shadow_offset_y", 4)
	add_child(title)

	subtitle = Label.new()
	subtitle.position = Vector2(390.0, 140.0)
	subtitle.size = Vector2(500.0, 28.0)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 14)
	subtitle.add_theme_color_override("font_color", Color("#89997e"))
	add_child(subtitle)

	language_button = _make_top_button(Vector2(790.0, 92.0), "PL")
	language_button.pressed.connect(_set_polish)
	language_eng_button = _make_top_button(Vector2(844.0, 92.0), "ENG")
	language_eng_button.pressed.connect(_set_english)

	button_box = VBoxContainer.new()
	button_box.position = Vector2(430.0, 188.0)
	button_box.size = Vector2(420.0, 354.0)
	button_box.add_theme_constant_override("separation", 7)
	add_child(button_box)

	status = Label.new()
	status.position = Vector2(390.0, 568.0)
	status.size = Vector2(500.0, 38.0)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size", 14)
	status.add_theme_color_override("font_color", Color("#ead994"))
	add_child(status)

	hint = Label.new()
	hint.position = Vector2(390.0, 624.0)
	hint.size = Vector2(500.0, 24.0)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color("#6b7767"))
	add_child(hint)

	splash_overlay = TextureRect.new()
	splash_overlay.name = "Splash"
	splash_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	splash_overlay.texture = load(SPLASH_PATH)
	splash_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	splash_overlay.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	splash_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	splash_overlay.gui_input.connect(_on_splash_input)
	add_child(splash_overlay)

	var age_warning_panel := ColorRect.new()
	age_warning_panel.name = "AgeWarning"
	age_warning_panel.position = Vector2(270.0, 665.0)
	age_warning_panel.size = Vector2(740.0, 40.0)
	age_warning_panel.color = Color(0.08, 0.015, 0.015, 0.96)
	age_warning_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	age_warning_panel.z_index = 20
	add_child(age_warning_panel)
	age_warning_label = Label.new()
	age_warning_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	age_warning_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	age_warning_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	age_warning_label.add_theme_font_size_override("font_size", 18)
	age_warning_label.add_theme_color_override("font_color", Color("#ffcf6a"))
	age_warning_panel.add_child(age_warning_label)
	refresh()


func _make_top_button(at: Vector2, text_value: String) -> Button:
	var button := Button.new()
	button.position = at
	button.size = Vector2(48.0, 30.0)
	button.text = text_value
	button.add_theme_font_size_override("font_size", 13)
	add_child(button)
	return button


func _make_menu_button(text_value: String, callback: Callable) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(420.0, 50.0)
	button.text = text_value
	button.add_theme_font_size_override("font_size", 17)
	button.pressed.connect(callback)
	button_box.add_child(button)
	return button


func _process(delta: float) -> void:
	if not visible:
		escape_was_down = false
		return
	if splash_overlay != null and splash_overlay.visible:
		var dismiss_key := (
			Input.is_key_pressed(KEY_ENTER)
			or Input.is_key_pressed(KEY_SPACE)
			or Input.is_key_pressed(KEY_ESCAPE)
		)
		splash_clock = 0.0 if dismiss_key else splash_clock - delta
		if splash_clock <= 0.0:
			splash_overlay.modulate.a = move_toward(
				splash_overlay.modulate.a, 0.0,
				delta / SPLASH_FADE_SECONDS
			)
			if splash_overlay.modulate.a <= 0.01:
				_finish_splash()
		escape_was_down = Input.is_key_pressed(KEY_ESCAPE)
		return
	var escape_down := Input.is_key_pressed(KEY_ESCAPE)
	if escape_down and not escape_was_down:
		if screen != "main":
			screen = "main"
			status.text = ""
			refresh()
		else:
			start_game()
	escape_was_down = escape_down


func _on_splash_input(event: InputEvent) -> void:
	if (
		(event is InputEventMouseButton and event.pressed)
		or (event is InputEventScreenTouch and event.pressed)
	):
		splash_clock = 0.0
		get_viewport().set_input_as_handled()


func _finish_splash() -> void:
	if splash_overlay == null:
		return
	splash_overlay.visible = false
	splash_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	splash_overlay.modulate.a = 0.0
	if is_instance_valid(button_box) and not button_box.get_children().is_empty():
		(button_box.get_child(0) as Control).grab_focus()


func start_game() -> void:
	var first_start := not menu_started
	# Na WWW musi wykonać się bezpośrednio w obsłudze kliknięcia użytkownika,
	# inaczej przeglądarka blokuje start tła i silnika jako autoplay.
	if game.audio_manager != null:
		game.audio_manager.activate_audio()
	if OS.has_feature("web"):
		JavaScriptBridge.eval(
			"if(screen.orientation&&screen.orientation.lock){screen.orientation.lock('landscape').catch(()=>{});}",
			true
		)
	else:
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)
	menu_started = true
	visible = false
	if first_start and game.analytics != null:
		game.analytics.track_play()


func toggle_language() -> void:
	game.set_language("ENG" if game.language == "PL" else "PL")
	refresh()


func _set_polish() -> void:
	game.set_language("PL")
	refresh()


func _set_english() -> void:
	game.set_language("ENG")
	refresh()


func _open_settings() -> void:
	screen = "settings"
	status.text = ""
	refresh()


func _open_developer() -> void:
	if not game.full_game_unlocked:
		status.text = _tr("KUP PEŁNĄ WERSJĘ GRY", "BUY THE FULL GAME")
		return
	screen = "developer"
	status.text = ""
	refresh()


func _open_unlock() -> void:
	screen = "unlock"
	status.text = ""
	refresh()


func _submit_unlock_code(value: String = "") -> void:
	var entered_code := value if not value.is_empty() else unlock_input.text
	if game.unlock_full_game(entered_code):
		screen = "main"
		status.text = _tr(
			"PEŁNA GRA ODBLOKOWANA",
			"FULL GAME UNLOCKED"
		)
	else:
		status.text = _tr(
			"NIEPRAWIDŁOWY KOD",
			"INVALID CODE"
		)
		unlock_input.select_all()
	refresh()


func _back() -> void:
	screen = "main"
	status.text = ""
	refresh()


func _toggle_fullscreen() -> void:
	var fullscreen := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_WINDOWED if fullscreen else DisplayServer.WINDOW_MODE_FULLSCREEN
	)
	refresh()


func _toggle_analytics() -> void:
	if game.analytics == null:
		return
	game.analytics.set_user_enabled(not game.analytics.user_enabled)
	status.text = _tr(
		"LICZNIK WYSYŁA TYLKO: INSTALACJĘ, SESJĘ I START GRY",
		"THE COUNTER SENDS ONLY: INSTALL, SESSION AND GAME START"
	)
	refresh()


func _save_local() -> void:
	status.text = (
		_tr("GRA ZAPISANA — NASTĘPNA SESJA ZACZNIE SIĘ NA FARMIE", "GAME SAVED — NEXT SESSION WILL START AT THE FARM")
		if game.save_game()
		else _tr("NIE UDAŁO SIĘ ZAPISAĆ GRY", "FAILED TO SAVE GAME")
	)


func _load_local() -> void:
	# Przeładowanie przywraca wyłącznie ręcznie zapisany postęp. Trasa,
	# położenie, cargo i NPC zawsze zaczynają nową sesję od farmy.
	get_tree().reload_current_scene()


func _exit_game() -> void:
	if OS.has_feature("web"):
		status.text = _tr("W PRZEGLĄDARCE ZAMKNIJ KARTĘ GRY", "CLOSE THE GAME TAB IN YOUR BROWSER")
	else:
		get_tree().quit()


func _add_developer_money(amount_dollars: int) -> void:
	game.money_cents = mini(2147483600, int(game.money_cents) + amount_dollars * 100)
	status.text = "DEVELOPER: +$%d  TOTAL: $%.2f" % [amount_dollars, game.money_cents / 100.0]


func _own_all_vehicles() -> void:
	for model_name in Catalog.TRACTORS:
		game.purchased_tractors[String(model_name)] = true
	status.text = _tr("DEVELOPER: WSZYSTKIE POJAZDY ODBLOKOWANE", "DEVELOPER: ALL VEHICLES OWNED")


func _own_all_trailers() -> void:
	for trailer_name in Catalog.TRAILERS:
		game.purchased_trailer_counts[String(trailer_name)] = 5
	status.text = _tr("DEVELOPER: PO 5 KAŻDEJ PRZYCZEPY", "DEVELOPER: 5 OF EVERY TRAILER OWNED")


func refresh() -> void:
	if not is_instance_valid(button_box):
		return
	for child in button_box.get_children():
		button_box.remove_child(child)
		child.queue_free()
	language_button.disabled = game.language == "PL"
	language_eng_button.disabled = game.language == "ENG"
	age_warning_label.text = _tr(
		"18+ — GRA ZAWIERA NIECENZURALNY JĘZYK I TREŚCI DLA DOROSŁYCH",
		"18+ — THE GAME CONTAINS STRONG LANGUAGE AND ADULT CONTENT"
	)
	if screen == "settings":
		subtitle.text = _tr("USTAWIENIA", "SETTINGS")
		var fullscreen := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		_make_menu_button(
			_tr("PEŁNY EKRAN: ", "FULLSCREEN: ") + (
				_tr("WŁ.", "ON") if fullscreen else _tr("WYŁ.", "OFF")
			),
			_toggle_fullscreen
		)
		_make_menu_button(
			_tr("ANONIMOWY LICZNIK: ", "ANONYMOUS COUNTER: ") + (
				_tr("WŁ.", "ON") if game.analytics.user_enabled else _tr("WYŁ.", "OFF")
			),
			_toggle_analytics
		)
		_make_menu_button(_tr("ZAPISZ POSTĘP", "SAVE PROGRESS"), _save_local)
		_make_menu_button(_tr("WCZYTAJ OSTATNI ZAPIS", "LOAD LAST SAVE"), _load_local)
		_make_menu_button(_tr("WRÓĆ", "BACK"), _back)
		hint.text = _tr(
			"BRAK AUTOZAPISU — KAŻDA SESJA ZACZYNA SIĘ NA FARMIE",
			"NO AUTOSAVE — EVERY SESSION STARTS AT THE FARM"
		)
	elif screen == "developer":
		subtitle.text = _tr("TRYB DEWELOPERSKI", "DEVELOPER MODE")
		_make_menu_button(_tr("DODAJ $1,000", "ADD $1,000"), func(): _add_developer_money(1000))
		_make_menu_button(_tr("DODAJ $10,000", "ADD $10,000"), func(): _add_developer_money(10000))
		_make_menu_button(_tr("ODBLOKUJ WSZYSTKIE POJAZDY", "OWN ALL VEHICLES"), _own_all_vehicles)
		_make_menu_button(_tr("ODBLOKUJ WSZYSTKIE PRZYCZEPY", "OWN ALL TRAILERS"), _own_all_trailers)
		_make_menu_button(_tr("WRÓĆ", "BACK"), _back)
		hint.text = _tr("ESC — WRÓĆ", "ESC — BACK")
	elif screen == "unlock":
		subtitle.text = _tr("ODBLOKUJ PEŁNĄ GRĘ", "UNLOCK THE FULL GAME")
		unlock_input = LineEdit.new()
		unlock_input.custom_minimum_size = Vector2(420.0, 50.0)
		unlock_input.placeholder_text = _tr(
			"WPISZ KOD ODBLOKOWUJĄCY",
			"ENTER UNLOCK CODE"
		)
		unlock_input.add_theme_font_size_override("font_size", 17)
		unlock_input.text_submitted.connect(_submit_unlock_code)
		button_box.add_child(unlock_input)
		_make_menu_button(_tr("ODBLOKUJ", "UNLOCK"), _submit_unlock_code)
		_make_menu_button(_tr("WRÓĆ", "BACK"), _back)
		hint.text = _tr(
			"KOD ODBLOKOWUJE POJAZDY, PRZYCZEPY I TRYB DEWELOPERSKI",
			"THE CODE UNLOCKS VEHICLES, TRAILERS AND DEVELOPER MODE"
		)
	else:
		subtitle.text = (
			_tr("PEŁNA WERSJA GRY", "FULL GAME")
			if game.full_game_unlocked
			else _tr("WERSJA DEMO", "DEMO VERSION")
		)
		start_button = _make_menu_button(
			_tr("WRÓĆ DO GRY", "RESUME GAME") if menu_started else _tr("URUCHOM GRĘ", "START GAME"),
			start_game
		)
		_make_menu_button(_tr("USTAWIENIA", "SETTINGS"), _open_settings)
		_make_menu_button(
			_tr(
				"PEŁNA GRA ODBLOKOWANA",
				"FULL GAME UNLOCKED"
			) if game.full_game_unlocked else _tr(
				"WPISZ KOD, ABY ODBLOKOWAĆ PEŁNĄ GRĘ",
				"ENTER CODE TO UNLOCK THE FULL GAME"
			),
			_open_unlock
		)
		_make_menu_button(_tr("TRYB DEWELOPERSKI", "DEVELOPER MODE"), _open_developer)
		_make_menu_button(_tr("WYJDŹ Z GRY", "EXIT GAME"), _exit_game)
		hint.text = _tr("ESC — ZAMKNIJ MENU", "ESC — CLOSE MENU")
	await get_tree().process_frame
	if (
		not button_box.get_children().is_empty()
		and (splash_overlay == null or not splash_overlay.visible)
	):
		(button_box.get_child(0) as Control).grab_focus()


func _tr(polish: String, english: String) -> String:
	return polish if game == null or game.language == "PL" else english
