extends SceneTree

const Catalog := preload("res://scripts/vehicle_catalog.gd")
const Alcohol := preload("res://scripts/alcohol_system.gd")

var frames := 0


func _initialize() -> void:
	var packed := load("res://main.tscn") as PackedScene
	if packed == null:
		push_error("Nie można załadować main.tscn")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)


func _process(_delta: float) -> bool:
	frames += 1
	if frames < 4:
		return false
	var game := root.get_node_or_null("Game")
	var required := [
		"Terrain", "Scenery", "ForegroundScenery", "RouteActors", "Ursus_C330", "Trailer_1", "Farmer",
		"RoadsideNpcs", "Camera2D", "Sky", "Weather", "TractorSmoke", "AudioManager",
		"CloudShadow",
		"Analytics",
		"HUD", "HUD/Shop", "HUD/DeliveryHud", "HUD/Dashboard",
		"HUD/TouchControls", "HUD/StripclubInterior", "HUD/MainMenu"
	]
	for node_name in required:
		if game == null or game.get_node_or_null(node_name) == null:
			push_error("Brak wymaganego węzła: %s" % node_name)
			quit(2)
			return true
	var texture_nodes := [
		"Ursus_C330/Body",
		"Ursus_C330/FrontWheel",
		"Ursus_C330/BackWheel",
		"Trailer_1/Body",
		"Trailer_1/FrontWheel",
		"Trailer_1/BackWheel",
		"Farmer/Sprite"
	]
	for node_path in texture_nodes:
		var sprite := game.get_node_or_null(node_path) as Sprite2D
		if sprite == null or sprite.texture == null:
			push_error("Nie załadowano tekstury: %s" % node_path)
			quit(3)
			return true
	game.active_trailer_names.clear()
	game.active_trailer_names.append("Trzytonowka_3t")
	game.rebuild_active_trailers()
	var added_second: bool = game.add_trailer()
	var added_third: bool = game.add_trailer()
	if not added_second or not added_third or game.trailers.size() != 3:
		push_error("Łańcuch nie przyjmuje dokładnie trzech przyczep.")
		quit(4)
		return true
	for index in range(3):
		game.trailer_cargo[index] = 1.0
	if not is_equal_approx(game._loaded_cargo_tons(), 9.0):
		push_error("Masa trzech załadowanych przyczep jest błędna.")
		quit(5)
		return true
	game._detach_last_trailer()
	if not is_equal_approx(game._loaded_cargo_tons(), 6.0):
		push_error("Odczepiona przyczepa nadal obciąża ciągnik.")
		quit(6)
		return true
	for model_name in Catalog.TRACTORS:
		var model: Dictionary = Catalog.tractor(model_name)
		for key in ["body", "front", "back"]:
			if not ResourceLoader.exists(String(model[key])):
				push_error("Brak warstwy %s pojazdu %s" % [key, model_name])
				quit(7)
				return true
	for trailer_name in Catalog.TRAILERS:
		var trailer_model: Dictionary = Catalog.trailer(trailer_name)
		if not ResourceLoader.exists(String(trailer_model.body)):
			push_error("Brak grafiki przyczepy %s" % trailer_name)
			quit(8)
			return true
	var alcohol_test = Alcohol.new()
	if int(alcohol_test.inventory.wine) != 10 or alcohol_test.drunkness != 100.0:
		push_error("Nieprawidłowy początkowy stan alkoholu.")
		quit(9)
		return true
	alcohol_test.selected_type = "spirit"
	alcohol_test.inventory.vodka = 1
	var drink_result: Dictionary = alcohol_test.drink(true)
	if not bool(drink_result.get("ok", false)) or alcohol_test.selected_type != "vodka":
		push_error("Zamienne wybieranie najdroższego posiadanego alkoholu nie działa.")
		quit(10)
		return true
	if alcohol_test.boost_target != 3.0 or alcohol_test.trip_horsepower_bonus != 30.0:
		push_error("Boost i premia mocy wódki są błędne.")
		quit(11)
		return true
	if game.dashboard.definitions.size() != 10:
		push_error("Brakuje indywidualnych desek rozdzielczych.")
		quit(12)
		return true
	if game.main_menu == null or game.touch_controls == null:
		push_error("Brakuje menu albo sterowania dotykowego.")
		quit(13)
		return true
	if game.analytics == null or game.analytics.configuration_status() != "disabled":
		push_error("Anonimowy licznik nie startuje bezpiecznie jako wyłączony.")
		quit(20)
		return true
	if game.scenery.tree_data.size() != 245 or game.scenery.mushroom_data.size() != 90:
		push_error("Proceduralny świat nie ma 245 drzew i 90 grzybów.")
		quit(14)
		return true
	var expected_club_x: float = (
		game.scenery.shop_positions[1] + game.scenery.shop_positions[2]
	) * 0.5
	if (
		game.scenery.get_node_or_null("StripclubOutside") == null
		or not is_equal_approx(game.scenery.stripclub_position, expected_club_x)
	):
		push_error("Stripclub nie stoi między drugim i trzecim sklepem.")
		quit(23)
		return true
	game.money_cents = 220000
	game.stripclub.open_club()
	var age_checkbox_style := game.stripclub.adult_confirmation.get_theme_stylebox("normal") as StyleBoxFlat
	if (
		not game.stripclub.is_open
		or not game.stripclub.age_gate.visible
		or game.stripclub.interior_active
		or game.stripclub.dancer.texture != null
		or age_checkbox_style == null
		or not is_equal_approx(age_checkbox_style.bg_color.r, age_checkbox_style.bg_color.g)
		or not is_equal_approx(age_checkbox_style.bg_color.g, age_checkbox_style.bg_color.b)
	):
		push_error("Bramka 18+ lub szary checkbox nie działają poprawnie.")
		quit(24)
		return true
	game.stripclub.birth_date_input.text = "01011980"
	game.stripclub._format_birth_date("01011980")
	if game.stripclub.birth_date_input.text != "01.01.1980":
		push_error("Pole daty urodzenia nie dodaje automatycznie kropek.")
		quit(38)
		return true
	game.stripclub.previous_birth_date_text = "01."
	game.stripclub.birth_date_input.text = "01"
	if game.stripclub.birth_date_input.text != "01":
		push_error("Automatyczna kropka blokuje kasowanie daty.")
		quit(39)
		return true
	game.stripclub.birth_date_input.text = "01.01.1980"
	game.stripclub._confirm_age_gate()
	if not game.stripclub.age_gate.visible or game.stripclub.age_gate_error.text.is_empty():
		push_error("Bramka 18+ wpuszcza bez zaznaczenia potwierdzenia.")
		quit(34)
		return true
	game.stripclub.birth_date_input.text = "31.02.2000"
	game.stripclub.adult_confirmation.button_pressed = true
	game.stripclub._confirm_age_gate()
	if not game.stripclub.age_gate.visible or game.stripclub.age_gate_error.text.is_empty():
		push_error("Bramka 18+ przyjęła nieprawidłową datę urodzenia.")
		quit(32)
		return true
	var test_today := {"year": 2026, "month": 8, "day": 15}
	if (
		game.stripclub._validate_birth_date("15.08.2008", test_today) != 0
		or game.stripclub._validate_birth_date("16.08.2008", test_today) != 2
		or game.stripclub._validate_birth_date("29.02.2007", test_today) != 1
	):
		push_error("Bramka 18+ błędnie wylicza urodziny lub lata przestępne.")
		quit(35)
		return true
	game.stripclub.birth_date_input.text = "01.01.1980"
	game.stripclub._confirm_age_gate()
	if (
		game.stripclub.age_gate.visible
		or not game.stripclub.interior_active
		or game.stripclub.dancer.texture == null
		or not game.audio_manager.radio_enabled
	):
		push_error("Poprawna weryfikacja 18+ nie otwiera wnętrza stripclubu.")
		quit(33)
		return true
	var club_dance_table: Node = game.stripclub.visual_root.get_node_or_null("DanceTable")
	if (
		club_dance_table == null
		or game.stripclub.visual_root.get_node_or_null("Bar") != null
		or game.stripclub.inside_farmer.z_index >= club_dance_table.z_index
		or club_dance_table.z_index >= game.stripclub.dancer.z_index
		or not is_equal_approx(game.stripclub.dancer.scale.x, 0.9741395)
		or not is_equal_approx(game.stripclub.inside_farmer.scale.x, 2.145)
		or game.stripclub.wine_button.position.x > 300.0
	):
		push_error("Nowe tło albo kolejność farmer-stolik-tancerka są błędne.")
		quit(30)
		return true
	var club_money_before: int = game.money_cents
	game.stripclub._buy_wine()
	if game.money_cents != club_money_before - 20000 or game.stripclub.selected_outfit != "bra":
		push_error("Pierwsze wino nie zmienia tańca lub ceny.")
		quit(25)
		return true
	game.stripclub._order_slim_girl()
	if game.stripclub.selected_character != "slim_girl_ginger":
		push_error("Zamawianie chudej dziewczyny nie działa.")
		quit(26)
		return true
	game.stripclub._buy_wine()
	game.stripclub._buy_wine()
	if game.stripclub.selected_outfit != "naked" or game.money_cents != 20000:
		push_error("Dwa wina dla chudej dziewczyny nie ustawiają tańca naked lub ceny.")
		quit(27)
		return true
	game.stripclub._buy_or_toggle_zoom()
	if not game.stripclub.zoom_unlocked or not game.stripclub.zoomed or game.money_cents != 0:
		push_error("Płatne odblokowanie zoomu nie działa.")
		quit(28)
		return true
	game.stripclub._apply_zoom(false)
	var dancer_half_height: float = (
		game.stripclub.DANCER_CONTENT_SIZE.y
		* game.stripclub.NORMAL_DANCER_SCALE * 0.5
	)
	var zoom_top: float = game.stripclub.visual_root.position.y + (
		game.stripclub.NORMAL_DANCER_POSITION.y - dancer_half_height
	) * game.stripclub.visual_root.scale.y
	var zoom_bottom: float = game.stripclub.visual_root.position.y + (
		game.stripclub.NORMAL_DANCER_POSITION.y + dancer_half_height
	) * game.stripclub.visual_root.scale.y
	if not is_equal_approx(zoom_top, 36.0) or not is_equal_approx(zoom_bottom, 684.0):
		push_error("Zoom nie zostawia 5%% zapasu nad i pod pełną sylwetką.")
		quit(31)
		return true
	var previous_row: int = game.stripclub.current_row
	game.stripclub._choose_next_row()
	if game.stripclub.row_count > 1 and game.stripclub.current_row == previous_row:
		push_error("Losowanie powtórzyło ten sam taniec bez przerwy.")
		quit(29)
		return true
	game.stripclub.close_club()
	game._update_visuals(1.0 / 60.0)
	if not is_finite(game.tractor_visual_y) or not is_finite(game.tractor_visual_angle):
		push_error("Sprężynowanie pojazdu zwróciło nieprawidłową pozycję.")
		quit(15)
		return true
	var metaltech: Dictionary = Catalog.trailer("Metaltech_4t")
	if not metaltech.has("loading_frames") or Array(metaltech.loading_frames).size() != 6:
		push_error("Metaltech nie ma sześciu klatek ładowania.")
		quit(16)
		return true
	game.baba_dialogue_state = -1
	game.language = "ENG"
	game.start_baba_dialogue()
	game._update_baba_dialogue(5.1)
	if game.baba_dialogue_state != 1 or "sell" not in game.baba_dialogue_text.text:
		push_error("Farmer nie odpowiada Babie w drugim kroku dialogu.")
		quit(17)
		return true
	game._update_baba_dialogue(5.1)
	game._update_baba_dialogue(5.1)
	if game.baba_dialogue_state != 3 or not game.baba_choice_panel.visible:
		push_error("Dialog Baby nie dochodzi do wyboru trzech odpowiedzi.")
		quit(18)
		return true
	game.touch_controls._process(0.016)
	if game.touch_controls.visible:
		push_error("Sterowanie jazdą zasłania dotykowy wybór dialogu Baby.")
		quit(21)
		return true
	for choice_index in range(3):
		var choice_button := game.baba_choice_panel.get_child(choice_index) as Button
		if choice_button == null or choice_button.pressed.get_connections().is_empty():
			push_error("Opcja %d dialogu Baby nie jest przyciskiem dotykowym." % (choice_index + 1))
			quit(22)
			return true
	var wine_before := int(game.alcohol.inventory.wine)
	(game.baba_choice_panel.get_child(1) as Button).pressed.emit()
	if int(game.alcohol.inventory.wine) != wine_before + 1:
		push_error("Dotykowe podwiezienie Baby za wino nie dodaje wina.")
		quit(19)
		return true
	game.dialogue_audio.stop()
	game.dialogue_audio.stream = null
	print("GODOT_SMOKE_OK: świat, pojazdy, stripclub, tańce, zakupy, radio, zapis i HUD działają.")
	game.free()
	quit(0)
	return true
