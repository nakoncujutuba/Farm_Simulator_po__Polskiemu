extends SceneTree

const VehicleCatalog = preload("res://scripts/vehicle_catalog.gd")


func _initialize() -> void:
	var scene := load("res://main.tscn") as PackedScene
	var game = scene.instantiate()
	root.add_child(game)
	for _frame in range(6):
		await process_frame

	if game.dashboard.visible:
		_fail("Kokpit jest widoczny w menu głównym.", game)
		return

	game.main_menu.visible = false
	# Ten test sprawdza cały katalog i funkcje pełnej wersji; blokady demo mają
	# osobne asercje w full_port_smoke_test.gd.
	game.full_game_unlocked = true
	game.player_in_tractor = true
	game._update_hud()
	var info_panel = game.get_node_or_null("HUD/InfoPanel")
	if (
		info_panel == null
		or info_panel.position != Vector2.ZERO
		or info_panel.size != game.HUD_PANEL_SIZE
	):
		_fail("Poziomy panel informacji nie przylega do lewego górnego rogu.", game)
		return
	if game.time_label != null or game.weather_label != null:
		_fail("HUD nadal zawiera zdublowany czas lub wiersz pogody.", game)
		return
	var visible_half_width: float = 640.0 / game.camera.zoom.x
	if (
		game.camera.position.x - visible_half_width > -225.0
		or game.camera.position.x + visible_half_width < 438.0
	):
		_fail("Startowy kadr nie pokazuje całej farmy od silosu do ostatniego budynku.", game)
		return
	if game.controls_label != null:
		_fail("Dolna instrukcja klawiatury nadal istnieje.", game)
		return
	if "/" not in String(game.seed_label.text):
		_fail("Licznik przyczep nie używa formatu podpięte/wszystkie.", game)
		return
	game._update_audio_and_smoke(0.016)
	if not game.dashboard.visible:
		_fail(
			"Kokpit nie pojawia się podczas jazdy traktorem. model=%s defs=%s menu=%s shop=%s farmer=%s celebration=%s"
			% [
				game.current_vehicle_name,
				game.dashboard.definitions.has(game.current_vehicle_name),
				game.main_menu.visible, game.shop_ui.visible,
				game.player_in_tractor, game.celebration_active
			],
			game
		)
		return
	game.delivery_state = "active"
	game.delivery_time = 8.0
	game._update_hud()
	if not game.delivery_hud.visible:
		_fail("Pasek dostawy nie pojawia się podczas aktywnego przejazdu.", game)
		return
	game.shop_ui.open_shop(true)
	game._update_hud()
	game._update_audio_and_smoke(0.016)
	if game.dashboard.visible:
		_fail("Kokpit zasłania ekran sklepu.", game)
		return
	if game.delivery_hud.visible:
		_fail("Pasek dostawy zasłania ekran sklepu.", game)
		return
	game.shop_ui.close_shop()
	game.delivery_state = "idle"

	game.purchased_trailer_counts["Trzytonowka_3t"] = 2
	game.active_trailer_names.clear()
	game.active_trailer_names.append("Trzytonowka_3t")
	game.rebuild_active_trailers()
	game.shop_ui.open_shop(false)
	game.shop_ui._set_category("trailer")
	if game.shop_ui.item_grid.get_child_count() != 6:
		_fail("Sklep nie pokazuje sześciu miniaturek przyczep.", game)
		return
	if game.shop_ui.trailer_checks.size() != 5:
		_fail("Panel przyczepy nie ma pięciu checkboxów kopii.", game)
		return
	for checkbox in game.shop_ui.trailer_checks:
		var checkbox_style := checkbox.get_theme_stylebox("normal") as StyleBoxFlat
		if (
			checkbox_style == null
			or not is_equal_approx(checkbox_style.bg_color.r, checkbox_style.bg_color.g)
			or not is_equal_approx(checkbox_style.bg_color.g, checkbox_style.bg_color.b)
		):
			_fail("Checkboxy w sklepie nie mają szarego podświetlenia.", game)
			return
	game.shop_ui._toggle_trailer_copy(1)
	await process_frame
	await process_frame
	if game.active_trailer_names.size() != 2 or not game.shop_ui.trailer_checks[1].button_pressed:
		_fail("Checkbox nie podłącza kolejnej posiadanej przyczepy.", game)
		return
	game.shop_ui._toggle_trailer_copy(1)
	await process_frame
	await process_frame
	if game.active_trailer_names.size() != 1:
		_fail("Checkbox nie odłącza zaznaczonej przyczepy.", game)
		return
	game.shop_ui._set_category("tractor")
	if game.shop_ui.item_grid.get_child_count() != 12:
		_fail("Sklep nie pokazuje dwunastu miniaturek pojazdów.", game)
		return
	game.shop_ui.close_shop()

	game.touch_controls.touch_capable = true
	game.tractor_x = game.START_X
	game.touch_controls._process(0.016)
	if not game.touch_controls.visible:
		_fail("Sterowanie dotykowe nie pojawia się w grze.", game)
		return
	for button_name in [
		"left_button", "right_button", "jump_button", "crouch_button",
		"drink_button", "radio_button", "cargo_button", "action_button",
		"couple_button", "rope_button", "shop_button"
	]:
		if game.touch_controls.get(button_name) == null:
			_fail("Brakuje przycisku dotykowego: %s" % button_name, game)
			return
	if not game.touch_controls.left_button.visible or not game.touch_controls.right_button.visible:
		_fail("Przyciski kierunku są ukryte podczas gry.", game)
		return
	if not game.touch_controls.shop_button.visible:
		_fail("Przycisk wejścia do sklepu nie pojawia się na farmie.", game)
		return
	if game.touch_controls.rope_button.position.y >= game.touch_controls.cargo_button.position.y:
		_fail("Lina nie znajduje się nad przyciskiem ładunku.", game)
		return
	if game.touch_controls.couple_button.position.y >= game.touch_controls.action_button.position.y:
		_fail("Przyczepa nie znajduje się nad przyciskiem pojazdu.", game)
		return
	if (
		game.touch_controls.shop_button.position.y != game.touch_controls.cargo_button.position.y
		or game.touch_controls.cargo_button.position.y != game.touch_controls.action_button.position.y
		or game.touch_controls.action_button.position.y != game.touch_controls.right_button.position.y
	):
		_fail("Dolny rząd F-L-E nie jest wyrównany z przyciskami kierunku.", game)
		return
	if (
		game.delivery_hud.position != Vector2(0.0, game.HUD_PANEL_SIZE.y)
		or not is_equal_approx(game.delivery_hud.size.x, game.HUD_PANEL_SIZE.x)
	):
		_fail("Pasek dostawy nie jest przyklejony do HUD-u lub ma inną szerokość.", game)
		return
	game.drink_quote_label.text = "Test dymku farmera"
	game._fit_plain_chat_panel(
		game.drink_quote_panel, game.drink_quote_label,
		game.drink_quote_label.text, 620.0, 300.0, 16
	)
	game.drink_quote_panel.visible = true
	game.drink_quote_clock = 2.0
	game._update_drink_bubble_position()
	var tractor_screen: Vector2 = game._world_to_screen(game.tractor.position)
	if game.drink_quote_panel.color != game.CHAT_BACKGROUND:
		_fail("Dymek farmera nie używa koloru tła HUD-u.", game)
		return
	if game.drink_quote_panel.size.y > 48.0:
		_fail("Tło krótkiego dymku farmera nadal ma zbyt duży pionowy margines.", game)
		return
	if game.drink_quote_panel.position.y + game.drink_quote_panel.size.y >= tractor_screen.y:
		_fail("Dymek farmera zasłania ciągnik zamiast wisieć nad nim.", game)
		return
	game.drink_quote_panel.visible = false
	for panel in [
		game.passenger_bubble, game.baba_dialogue_panel,
		game.sale_bubble_panel, game.baba_choice_background
	]:
		if panel.color != game.CHAT_BACKGROUND:
			_fail("Nie wszystkie dialogi używają wspólnego ciemnego tła.", game)
			return
	game._show_baba_dialogue_line("BABA", "Chłopie, dokąd jedziesz?", 0, true)
	var baba_bottom: float = (
		game.baba_dialogue_panel.position.y + game.baba_dialogue_panel.size.y
	)
	if baba_bottom >= tractor_screen.y - 90.0:
		_fail("Dialog Baby nadal jest zbyt nisko i zasłania zestaw.", game)
		return
	game.baba_dialogue_panel.visible = false
	game.baba_choice_panel.visible = true
	game.baba_choice_background.visible = true
	game._position_baba_choice_panel()
	if (
		game.baba_choice_panel.position
		!= game.baba_choice_background.position + Vector2(8.0, 8.0)
	):
		_fail("Wybór 1/2/3 nie mieści się na wspólnym tle dialogowym.", game)
		return
	game.baba_choice_panel.visible = false
	game.baba_choice_background.visible = false

	if (
		game.get_node_or_null("BackgroundTreeWind") == null
		or game.get_node_or_null("ForegroundTreeWind") == null
	):
		_fail("Brakuje lekkiego wiatru dla obu warstw drzew.", game)
		return

	for model_name in VehicleCatalog.TRACTORS.keys():
		game.switch_vehicle_model(String(model_name))
		var hitch: Vector2 = game.tractor.rear_hitch_offset()
		if hitch.x >= game.tractor.back_axle_offset():
			_fail("Zaczep pojazdu %s nie znajduje się za tylną osią." % model_name, game)
			return
		if game.tractor.back_wheel_sprite != null and hitch.y <= game.tractor.back_wheel_sprite.position.y:
			_fail("Zaczep pojazdu %s nadal wisi nad dolną częścią koła." % model_name, game)
			return

	game.switch_vehicle_model("Fiat 126p")
	if not is_equal_approx(float(game.current_vehicle_data.ground_sink), 7.0):
		_fail("Fiat nie ma poprawionej głębokości osadzenia kół.", game)
		return
	if game.tractor.extra_wheel_sprite == null:
		_fail("Fiat nie ma drugiego koła tylnej osi.", game)
		return
	game.farmer.start_manual_drink(true)
	game._exit_tractor()
	game._update_visuals(0.016)
	if (
		game.farmer.scale != Vector2.ONE
		or game.farmer.state != game.farmer.FarmerState.IDLE
		or game.farmer.activity != game.farmer.FarmerActivity.NONE
		or not game.farmer.sprite.visible
		or game.farmer.activity_sprite.visible
	):
		_fail("Farmer zachował małą siedzącą animację po wyjściu z pojazdu.", game)
		return
	game.farmer.start_manual_drink(false)
	game._enter_tractor()
	game._update_visuals(0.016)
	if (
		game.farmer.state != game.farmer.FarmerState.SEATED
		or game.farmer.activity != game.farmer.FarmerActivity.NONE
	):
		_fail("Farmer zachował animację pieszą po wejściu do pojazdu.", game)
		return
	game._exit_tractor()
	game.farmer.start_manual_drink(false)
	game.baba_dialogue_state = -1
	game.start_baba_dialogue()
	if (
		game.farmer.scale != Vector2.ONE
		or game.farmer.state != game.farmer.FarmerState.IDLE
		or game.farmer.activity != game.farmer.FarmerActivity.NONE
	):
		_fail("Rozmowa z Babą nie przywraca pełnego stojącego farmera.", game)
		return
	game._finish_baba_dialogue(3)

	var npc = game.roadside_npcs
	var shop_x: float = npc.shops[0]
	game.player_in_tractor = true
	game.tractor_x = npc.girl_xs[0]
	game.tractor_speed = 1.0
	for _step in range(120):
		npc._update_girls(1.0 / 60.0)
	if not npc.girl_inside[0]:
		_fail("Sklepikarka nie dobiegła do okna.", game)
		return
	if npc.girls[0].z_index != -13:
		_fail("Sklepikarka chowa się za elewacją sklepu.", game)
		return
	if absf(npc.girls[0].position.x - (shop_x + 62.0)) > 4.0:
		_fail("Sklepikarka zatrzymała się poza prawym oknem.", game)
		return
	npc.mietek_shop = 0
	game.tractor_x = shop_x - 122.0
	npc._update_mietek(0.19)
	var expected_vomit_frames: Array = [1, 2, 3, 4, 5, 8, 10, 8, 5, 3]
	if npc.mietek.sequence != expected_vomit_frames:
		_fail("Mietek nie używa pełnej animacji wymiotowania z wersji Windows.", game)
		return
	for frame_index in npc.mietek.sequence:
		if int(frame_index) < 0 or int(frame_index) >= 12:
			_fail("Animacja Mietka zawiera pustą klatkę i może znikać.", game)
			return
	game.tractor_x = shop_x + 600.0
	npc._update_mietek(0.19)
	if npc.mietek.sequence != [1]:
		_fail("Mietek znika zamiast siedzieć spokojnie poza zasięgiem gracza.", game)
		return

	game.switch_vehicle_model("Ursus C-330")
	game.player_in_tractor = true
	for index in range(game.trailer_attached.size()):
		game.trailer_attached[index] = index == 0
		game.trailer_cargo[index] = 1.0 if index == 0 else 0.0
	game.delivery_state = "active"
	game.delivery_time = 42.5
	game.tractor_x = game.SALE_X - 85.0
	game._start_cargo_action("unloading")
	if game.delivery_state != "arrived":
		_fail("Rozładunek na skraju strefy nie zatrzymał czasu dostawy.", game)
		return
	for _step in range(240):
		game._update_cargo_action(1.0 / 60.0)
		if game.celebration_active:
			break
	if not game.celebration_active or not game.delivery_result_panel.visible:
		_fail("Po rozładunku nie pojawia się komunikat końcowy.", game)
		return
	game._update_visuals(0.016)
	if (
		game.farmer.scale != Vector2.ONE
		or game.farmer.activity != game.farmer.FarmerActivity.NONE
		or game.farmer.state == game.farmer.FarmerState.SEATED
	):
		_fail("Farmer przy skokach po sprzedaży nadal używa małej pozycji z traktora.", game)
		return
	if not String(game.sale_bubble_label.text).begins_with("[FARMER]"):
		_fail("Brakuje końcowej kwestii farmera.", game)
		return
	if "021[FARMER]" not in String(game.dialogue_audio.stream.resource_path):
		_fail("Pierwsza końcowa kwestia farmera nie ma nagrania.", game)
		return
	game._update_delivery_celebration(3.2)
	if "022[FARMER]" not in String(game.dialogue_audio.stream.resource_path):
		_fail("Kwestia „Idziem w balet” nie ma nagrania.", game)
		return

	print("GODOT_UI_DELIVERY_OK: Fiat, pełne sterowanie dotykowe, sklep, kokpit oraz teksty i audio finału dostawy działają.")
	game.free()
	quit(0)


func _fail(message: String, game) -> void:
	push_error(message)
	game.free()
	quit(1)
