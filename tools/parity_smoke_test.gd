extends SceneTree

const Catalog := preload("res://scripts/vehicle_catalog.gd")


func _initialize() -> void:
	var scene: PackedScene = load("res://main.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.main_menu.visible = false
	game.language = "ENG"

	game.current_vehicle_name = "Ursus C-330"
	game.current_vehicle_data = Catalog.tractor("Ursus C-330")
	game.alcohol.trip_horsepower_bonus = 0.0
	game.alcohol.boost_multiplier = 1.0
	var c330_targets := [
		game._calculate_climb_target_kmh(0.16, 3.0),
		game._calculate_climb_target_kmh(0.16, 6.0),
		game._calculate_climb_target_kmh(0.16, 9.0)
	]
	if not is_equal_approx(c330_targets[0], 10.0) or not is_equal_approx(c330_targets[1], 5.0) or not is_equal_approx(c330_targets[2], 1.0):
		_fail("Balans C-330 3/6/9 t nie wynosi 10/5/1 km/h.", game)
		return

	game.current_vehicle_name = "John Deere 6120M"
	game.current_vehicle_data = Catalog.tractor("John Deere 6120M")
	if not is_equal_approx(game._calculate_climb_target_kmh(0.16, 3.0), 20.0):
		_fail("Ciągnik 600 KM nie jedzie dwa razy szybciej od bazowych 300 KM.", game)
		return

	game.current_vehicle_name = "Ursus C-330"
	game.current_vehicle_data = Catalog.tractor("Ursus C-330")
	game.alcohol.trip_horsepower_bonus = 10.0
	if (
		not is_equal_approx(game._effective_max_speed_kmh(), 35.5)
		or not is_equal_approx(game._calculate_climb_target_kmh(0.16, 3.0), 10.5)
	):
		_fail("Każde +10 KM nie daje dokładnie +0,5 km/h na trasie i pod górę.", game)
		return
	game.alcohol.trip_horsepower_bonus = 0.0

	game.long_rope_enabled = false
	var short_first: float = game._current_coupling_distance(0)
	var short_second: float = game._current_coupling_distance(1)
	game.long_rope_enabled = true
	if game._current_coupling_distance(0) <= short_first or not is_equal_approx(game._current_coupling_distance(1), short_second):
		_fail("K nie wydłuża wyłącznie pierwszego połączenia.", game)
		return

	game.switch_vehicle_model("Fiat 126p")
	var fiat_acceleration: float = game._drive_acceleration_px(
		100.0 * game.KMH_TO_PIXELS, 23.0 / game.BASE_HORSEPOWER, 1.0
	)
	if not is_equal_approx(game._vehicle_acceleration_multiplier(), 8.0):
		_fail("Fiat 126p nie ma poprawionego mnożnika przyspieszenia.", game)
		return
	for attached in game.trailer_attached:
		if attached:
			_fail("Fiat 126p odziedziczył przyczepę traktora.", game)
			return
	game.switch_vehicle_model("Autosan H9-21")
	var autosan_acceleration: float = game._drive_acceleration_px(
		88.0 * game.KMH_TO_PIXELS, 150.0 / game.BASE_HORSEPOWER, 1.0
	)
	if fiat_acceleration <= autosan_acceleration:
		_fail(
			"Fiat nadal rozpędza się wolniej od Autosana: %.2f <= %.2f"
			% [fiat_acceleration, autosan_acceleration],
			game
		)
		return
	game.switch_vehicle_model("Ursus C-330")
	if game._attached_trailer_count() != game.trailers.size():
		_fail("Powrót z auta do traktora nie przywraca zestawu.", game)
		return

	game.delivery_state = "countdown"
	game.delivery_countdown = 0.1
	game.delivery_time = 12.0
	game._update_delivery_state(0.2)
	if game.delivery_state != "active" or game.delivery_time != 0.0:
		_fail("Sekwencja 3-2-1 nie uruchamia timera od zera.", game)
		return

	var old_weather: int = game.weather.weather
	game.weather.configure(game.terrain.world_seed + 9973, old_weather)
	if game.weather.weather == old_weather:
		_fail("Pogoda następnego przejazdu powtórzyła poprzedni stan.", game)
		return

	game.alcohol.boost_multiplier = 3.5
	if game._effective_horsepower() < 1049.9:
		_fail("Boost alkoholu nie obejmuje całej mocy ciągnika.", game)
		return
	game.alcohol.boost_multiplier = 1.0
	var nine_tons_without_boost: float = game._calculate_climb_target_kmh(0.16, 9.0)
	game.alcohol.boost_multiplier = 2.0
	var nine_tons_mid_boost: float = game._calculate_climb_target_kmh(0.16, 9.0)
	game.alcohol.boost_multiplier = 3.0
	var nine_tons_moonshine: float = game._calculate_climb_target_kmh(0.16, 9.0)
	if (
		not is_equal_approx(nine_tons_without_boost, 1.0)
		or nine_tons_mid_boost <= nine_tons_without_boost
		or nine_tons_mid_boost >= nine_tons_moonshine
		or not is_equal_approx(nine_tons_moonshine, 10.0)
	):
		_fail(
			"Boost x3 nie zmienia trzech pełnych przyczep w obciążenie odpowiadające jednej: %.1f / %.1f / %.1f km/h"
			% [nine_tons_without_boost, nine_tons_mid_boost, nine_tons_moonshine],
			game
		)
		return
	game.alcohol.boost_multiplier = 1.0

	var trzy: Dictionary = Catalog.trailer("Trzytonowka_3t")
	if Array(trzy.action_loading).size() != 5 or Array(trzy.action_unloading).size() != 7 or Array(trzy.action_lowering).size() != 5:
		_fail("Trzytonówka nie ma kompletu 5/7/5 klatek operacji.", game)
		return

	print("GODOT_PARITY_OK: uciąg, boost, pojazdy drogowe, O/K, 3-2-1, pogoda i animacje przyczepy są zgodne.")
	game.free()
	quit(0)


func _fail(message: String, game) -> void:
	push_error(message)
	game.free()
	quit(1)
