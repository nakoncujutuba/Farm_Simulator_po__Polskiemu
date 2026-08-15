extends SceneTree


func _initialize() -> void:
	var scene := load("res://main.tscn") as PackedScene
	var game = scene.instantiate()
	root.add_child(game)
	for _frame in range(6):
		await process_frame
	game.main_menu.visible = false
	game.full_game_unlocked = true

	if game.unlock_full_game("alejestemnajebany", false):
		_fail("Stare hasło nadal odblokowuje tryb developerski.", game)
		return
	if not game.unlock_full_game("bimber", false):
		_fail("Nowe hasło bimber nie odblokowuje trybu developerskiego.", game)
		return

	game.switch_vehicle_model("Autosan H9-21")
	game._place_world_immediately()
	var bus_data: Dictionary = game.current_vehicle_data
	var driver_top: float = (
		float(bus_data.seat_y)
		- 161.0 * game.farmer.SEATED_SCALE * float(bus_data.occupant_scale)
	)
	var bus_body_top: float = (
		game.tractor.body_sprite.position.y
		- game.tractor.body_sprite.texture.get_height()
			* game.tractor.body_sprite.scale.y * 0.5
	)
	if float(bus_data.seat_x) <= 45.0 or driver_top < bus_body_top + 4.0:
		_fail("Kierowca Autosana nie mieści się w przedniej kabinie.", game)
		return
	game.route_actors.baba_mode = "riding"
	game.route_actors._update_baba(0.0)
	if game.route_actors.baba.visible:
		_fail("Baba jest rysowana na zewnątrz Autosana zamiast w środku.", game)
		return

	game.switch_vehicle_model("Fiat 126p")
	var strongest_break := 0.0
	var strongest_x: float = game.tractor_x
	for sample_x in range(400, 23600, 40):
		game.tractor_x = float(sample_x)
		game.vehicle_pose_initialized = false
		game._update_visuals(0.0)
		var break_angle: float = absf(game.tractor.integrated_trailer_root.rotation)
		if break_angle > strongest_break:
			strongest_break = break_angle
			strongest_x = float(sample_x)
	if not game.tractor.has_integrated_trailer() or strongest_break < deg_to_rad(1.0):
		_fail("Przyczepka Fiata nadal nie reaguje niezależnie na profil drogi.", game)
		return
	game.tractor_x = strongest_x
	game.vehicle_pose_initialized = false
	game._update_visuals(0.0)
	game.route_actors.baba_mode = "riding"
	game.route_actors._update_baba(0.0)
	var expected_passenger: Vector2 = game.tractor.integrated_trailer_passenger_world_position()
	if (
		not game.route_actors.baba.visible
		or game.route_actors.baba.position.distance_to(expected_passenger) > 0.1
		or absf(
			wrapf(
				game.route_actors.baba.rotation
				- game.tractor.integrated_trailer_world_rotation(),
				-PI, PI
			)
		) > 0.001
	):
		_fail("Baba nie jedzie na ruchomej przyczepce Fiata.", game)
		return

	print(
		"GODOT_VEHICLE_PASSENGER_OK: hasło bimber, kabina Autosana, pasażerka i ruchoma przyczepka Fiata działają."
	)
	game.free()
	quit(0)


func _fail(message: String, game) -> void:
	push_error(message)
	game.free()
	quit(1)
