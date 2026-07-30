extends SceneTree


func _initialize() -> void:
	var scene := load("res://main.tscn") as PackedScene
	var game = scene.instantiate()
	root.add_child(game)
	for _frame in range(6):
		await process_frame

	game.main_menu.visible = false
	game.full_game_unlocked = true
	game.player_in_tractor = true
	game.switch_vehicle_model("Ursus C-330")
	game.tractor_x = game.START_X + 280.0
	game.trailer_xs[0] = game.tractor_x - game._current_coupling_distance(0)
	game._place_world_immediately()
	game.camera.position_smoothing_enabled = false
	game.camera.position = Vector2(
		game.tractor_x - 80.0, game.terrain.height_at(game.tractor_x) - 32.0
	)
	game.trailers[0].show_action_visual("unloading", 0.29)
	game._update_visuals(0.0)
	for _frame in range(8):
		await process_frame
	var result_unloading := root.get_texture().get_image().save_png(
		"res://.godot/trzytonowka_unloading_f05_preview.png"
	)

	game.trailers[0].clear_action_visual(1.0)
	game.switch_vehicle_model("Fiat 126p")
	game._update_visuals(0.0)
	game.farmer.start_manual_drink(true)
	game._exit_tractor()
	game._update_visuals(0.0)
	for _frame in range(8):
		await process_frame
	var result_farmer := root.get_texture().get_image().save_png(
		"res://.godot/farmer_exit_preview.png"
	)

	var ok := result_unloading == OK and result_farmer == OK
	print("REGRESSION_PREVIEWS_OK" if ok else "REGRESSION_PREVIEWS_FAILED")
	game.queue_free()
	for _frame in range(4):
		await process_frame
	quit(0 if ok else 1)
