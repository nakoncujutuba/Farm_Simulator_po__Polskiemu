extends SceneTree

const GameScript := preload("res://scripts/game.gd")
const Catalog := preload("res://scripts/vehicle_catalog.gd")
const Alcohol := preload("res://scripts/alcohol_system.gd")
const RouteActors := preload("res://scripts/route_actors.gd")


func _initialize() -> void:
	var defaults = GameScript.new()
	if defaults.money_cents != 50000:
		_fail("Nowa gra nie rozpoczyna się z $500.")
		defaults.free()
		return
	defaults.free()

	var scene := load("res://main.tscn") as PackedScene
	var game = scene.instantiate()
	root.add_child(game)
	for _frame in range(5):
		await process_frame

	if Catalog.TRACTORS.size() != 12 or Catalog.TRAILERS.size() != 6:
		_fail("Katalog nie zawiera 12 pojazdów i 6 przyczep.", game)
		return
	if game.active_trailer_names.size() > 3:
		_fail("Zapis dopuścił więcej niż trzy aktywne przyczepy.", game)
		return
	for owned_name in ["Ursus C-330", "Fiat 126p", "Autosan H9-21"]:
		if not game.purchased_tractors.has(owned_name):
			_fail("Brakuje startowego pojazdu: %s" % owned_name, game)
			return

	if game.scenery.shop_positions.size() != 3:
		_fail("Trasa nie ma trzech sklepów.", game)
		return
	var expected_types: Array = Array(game.scenery.shop_types).duplicate()
	expected_types.sort()
	if expected_types != [0, 1, 2]:
		_fail("Sklepy nie występują w losowej kolejności bez powtórzeń.", game)
		return
	var route_length: float = game.SALE_X - 70.0
	for index in range(3):
		var expected_x := 70.0 + route_length * (float(index + 1) / 5.0)
		if not is_equal_approx(game.scenery.shop_positions[index], expected_x):
			_fail("Sklep %d nie leży na wymaganym podziale trasy." % (index + 1), game)
			return

	var fresh_actors = RouteActors.new()
	fresh_actors.process_mode = Node.PROCESS_MODE_DISABLED
	fresh_actors.configure(game, game.terrain, game.scenery.shop_positions)
	game.add_child(fresh_actors)
	await process_frame
	var deer_expected := 70.0 + route_length * (4.0 / 7.0)
	var calf_expected := 70.0 + route_length * 0.5
	if not is_equal_approx(fresh_actors.deer_x, deer_expected):
		_fail("Jeleń nie startuje w 4/7 trasy.", game)
		return
	if not is_equal_approx(fresh_actors.calf_x, calf_expected):
		_fail("Cielak nie startuje w połowie trasy.", game)
		return
	fresh_actors.queue_free()

	var trees: Array = game.scenery.tree_data.duplicate()
	trees.sort_custom(func(a, b): return float(a.x) < float(b.x))
	for index in range(1, trees.size()):
		var previous: Dictionary = trees[index - 1]
		var current: Dictionary = trees[index]
		var minimum_gap := float(previous.trunk_width) * 0.5 + float(current.trunk_width) * 0.5 + 7.0
		if float(current.x) - float(previous.x) + 0.001 < minimum_gap:
			_fail("Pnie drzew nachodzą na siebie.", game)
			return

	var alcohol = Alcohol.new()
	var expected_prices := {
		"wine": 100, "spirit_wine": 300, "vodka": 1000,
		"moonshine": 1399, "spirit": 3000
	}
	for drink_name in expected_prices:
		if int(Alcohol.TYPES[drink_name].price) != int(expected_prices[drink_name]):
			_fail("Błędna cena trunku: %s" % drink_name, game)
			return
	if alcohol.inventory.wine != 10 or alcohol.drunkness != 100.0 or alcohol.happiness != 50.0:
		_fail("Stan startowy farmera nie odpowiada wersji Windows.", game)
		return
	if alcohol.permille < 0.64 or alcohol.permille > 0.66:
		_fail("Widmark dla startowego wina jest błędny.", game)
		return

	var required_counts := {
		"res://assets/audio/radio": 6,
		"res://assets/audio/dialogue": 21,
		"res://assets/audio/dialogue/polish/no_drunk_no_drive": 8,
		"res://assets/audio/dialogue/polish/alcohol": 75
	}
	for directory_path in required_counts:
		var ogg_count := _count_extension(String(directory_path), ".ogg")
		if ogg_count < int(required_counts[directory_path]):
			_fail("Za mało plików OGG w %s: %d" % [directory_path, ogg_count], game)
			return
	if not ResourceLoader.exists("res://assets/audio/dialogue/polish/[FARMER]3-2-1-start_.ogg"):
		_fail("Brakuje głosu sekwencji 3-2-1-START.", game)
		return
	if ResourceLoader.exists("res://assets/audio/dialogue/polish/alcohol/vino_021.ogg"):
		_fail("Błędny plik vino_021.ogg nadal znajduje się w grze.", game)
		return
	if (
		game.main_menu.menu_background == null
		or game.main_menu.splash_overlay == null
		or not game.main_menu.splash_overlay.visible
		or String(game.main_menu.menu_background.texture.resource_path)
			!= "res://assets/ui/menu/menu_background.png"
		or String(game.main_menu.splash_overlay.texture.resource_path)
			!= "res://assets/ui/menu/splash.png"
	):
		_fail("Ekran startowy lub tło menu nie zostały poprawnie podłączone.", game)
		return
	game.main_menu._finish_splash()

	game.main_menu.screen = "main"
	game.full_game_unlocked = false
	game.main_menu.refresh()
	await process_frame
	if game.main_menu.button_box.get_child_count() != 5:
		_fail("Menu główne nie ma nowej pozycji kodu pełnej gry.", game)
		return
	game.main_menu._open_developer()
	await process_frame
	if game.main_menu.screen != "main" or "KUP PEŁNĄ" not in String(game.main_menu.status.text):
		_fail("Tryb deweloperski nie jest zablokowany w wersji demo.", game)
		return
	game.main_menu._open_unlock()
	await process_frame
	if (
		game.main_menu.screen != "unlock"
		or game.main_menu.unlock_input == null
		or game.main_menu.button_box.get_child_count() != 3
	):
		_fail("Ekran wpisywania kodu nie ma pola, przycisku i powrotu.", game)
		return
	if game.unlock_full_game("zly-kod", false):
		_fail("Nieprawidłowy kod odblokował pełną grę.", game)
		return
	if game.unlock_full_game("alejestemnajebany", false):
		_fail("Stary kod nadal odblokowuje pełną grę.", game)
		return
	if not game.unlock_full_game("bimber", false):
		_fail("Prawidłowy kod nie odblokował pełnej gry.", game)
		return
	game.main_menu._open_developer()
	await process_frame
	if game.main_menu.button_box.get_child_count() != 5:
		_fail("Tryb deweloperski nie ma pięciu opcji.", game)
		return
	game.main_menu._open_settings()
	await process_frame
	if game.main_menu.button_box.get_child_count() != 4:
		_fail("Ustawienia nie mają ekranu, ręcznego zapisu, odczytu i powrotu.", game)
		return
	game.language = "ENG"
	game.alcohol.language = "ENG"
	game.main_menu._back()
	await process_frame
	if "START" not in String(game.main_menu.start_button.text).to_upper() and not game.main_menu.menu_started:
		_fail("Menu nie przełącza tekstów na język angielski.", game)
		return

	game.full_game_unlocked = false
	if (
		not game.is_catalog_item_demo_locked("tractor", "Zetor 7245")
		or game.is_catalog_item_demo_locked("tractor", "Massey Ferguson 255")
		or not game.is_catalog_item_demo_locked("trailer", "Sztywniara_3t")
		or game.is_catalog_item_demo_locked("trailer", "Trzytonowka_3t")
	):
		_fail("Granice katalogu wersji demo są nieprawidłowe.", game)
		return
	game.current_vehicle_name = "John Deere 8R 410"
	game.active_trailer_names.clear()
	game.active_trailer_names.append("Sztywniara_3t")
	game.active_trailer_names.append("Trzytonowka_3t")
	game._apply_demo_catalog_limits()
	if game.current_vehicle_name != "Ursus C-330" or game.active_trailer_names != ["Trzytonowka_3t"]:
		_fail("Stary zapis omija blokady katalogu demo.", game)
		return

	if not FileAccess.file_exists("res://export_presets.cfg"):
		_fail("Brakuje presetów eksportu Windows/Web.", game)
		return
	if not FileAccess.file_exists("res://export/web/index.html"):
		_fail("Brakuje gotowego eksportu Web.", game)
		return
	if not FileAccess.file_exists("res://export/windows/Farm_Simulator_XDD_Godot.exe"):
		_fail("Brakuje gotowego eksportu Windows.", game)
		return

	print("GODOT_FULL_PORT_OK: katalog, trasa, NPC, audio, ekonomia, menu, języki i oba eksporty są kompletne.")
	game.free()
	quit(0)


func _count_extension(directory_path: String, extension: String) -> int:
	var directory := DirAccess.open(directory_path)
	if directory == null:
		return 0
	var count := 0
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		if not directory.current_is_dir() and entry.to_lower().ends_with(extension):
			count += 1
		entry = directory.get_next()
	directory.list_dir_end()
	return count


func _fail(message: String, game = null) -> void:
	push_error(message)
	if game != null:
		game.free()
	quit(1)
