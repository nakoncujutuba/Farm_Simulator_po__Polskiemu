extends SceneTree


func _initialize() -> void:
	var scene := load("res://main.tscn") as PackedScene
	var game = scene.instantiate()
	root.add_child(game)
	for _frame in range(6):
		await process_frame

	if not is_equal_approx(game.tractor_x, game.START_X):
		_fail("Gra odtworzyła pozycję pojazdu zamiast wystartować na farmie.", game)
		return
	if absf(game.tractor_speed) > 0.001 or not game.player_in_tractor:
		_fail("Nowa sesja nie zaczyna się nieruchomo i w pojeździe.", game)
		return
	if game.delivery_state != "idle" or game.delivery_time != 0.0:
		_fail("Nowa sesja odziedziczyła rozpoczętą dostawę.", game)
		return
	for cargo_fraction in game.trailer_cargo:
		if float(cargo_fraction) > 0.001:
			_fail("Nowa sesja odziedziczyła zboże z poprzedniego przejazdu.", game)
			return
	if not game.route_actors.first_route_active:
		_fail("Nowa sesja nie przywróciła pierwszej trasy i jej aktorów.", game)
		return

	game.audio_manager.update_audio(0.0, 35.0, 0.0, false, true)
	var background_linear := db_to_linear(game.audio_manager.background.volume_db)
	var engine_linear := db_to_linear(game.audio_manager.engine.volume_db)
	var master_bus := AudioServer.get_bus_index("Master")
	var master_linear := db_to_linear(AudioServer.get_bus_volume_db(master_bus))
	if absf(background_linear - 0.30) > 0.002:
		_fail("Tło nie zostało ściszone z 60% do 30%.", game)
		return
	if absf(engine_linear - 0.364) > 0.002:
		_fail("Silnik nie został ściszony o 30%.", game)
		return
	if absf(master_linear - 0.70) > 0.002:
		_fail("Cała gra nie została ściszona globalnie o 30%.", game)
		return

	var temporary_path := "user://farm_simulator_xdd_save_test.cfg"
	game.save_path = temporary_path
	game.tractor_x = game.SALE_X
	game.tractor_speed = 123.0
	game.delivery_state = "active"
	game.delivery_time = 88.0
	if not game.trailer_cargo.is_empty():
		game.trailer_cargo[0] = 1.0
	if not game.save_game():
		_fail("Ręczny zapis nie utworzył pliku.", game)
		return
	var config := ConfigFile.new()
	if config.load(temporary_path) != OK:
		_fail("Nie można odczytać ręcznego zapisu.", game)
		return
	for forbidden in [
		["vehicle", "tractor_x"], ["vehicle", "tractor_speed"],
		["vehicle", "trailer_cargo"], ["delivery", "state"],
		["delivery", "elapsed"], ["actors", "baba_x"]
	]:
		if config.has_section_key(String(forbidden[0]), String(forbidden[1])):
			_fail("Ręczny zapis zawiera stan przejazdu: %s/%s" % forbidden, game)
			return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary_path))

	print("GODOT_SAVE_AUDIO_OK: brak autosave, start na farmie, globalne -30% i nowy miks audio działają.")
	game.free()
	quit(0)


func _fail(message: String, game) -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://farm_simulator_xdd_save_test.cfg"))
	push_error(message)
	game.free()
	quit(1)
