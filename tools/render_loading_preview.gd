extends SceneTree


func _initialize() -> void:
	var scene: PackedScene = load("res://main.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	for _frame in range(4):
		await process_frame
	var menu = game.get_node_or_null("HUD/MainMenu")
	if menu != null:
		menu.visible = false
	game.camera.enabled = true
	game.tractor_x = 500.0
	game.trailer_attached[0] = true
	game.trailer_xs[0] = game.tractor_x - game._current_coupling_distance(0)
	game.trailer_cargo[0] = 0.58
	game.trailers[0].show_action_visual("loading", 0.58)
	game._place_world_immediately()
	game.camera.position_smoothing_enabled = false
	game.camera.position = Vector2(640.0, game.terrain.height_at(game.tractor_x) - 65.0)
	await process_frame
	await process_frame
	var image := root.get_texture().get_image()
	var result := image.save_png("res://.godot/loading_preview.png")
	print("GODOT_LOADING_PREVIEW_OK" if result == OK else "GODOT_LOADING_PREVIEW_FAILED")
	game.queue_free()
	await process_frame
	await process_frame
	quit(0 if result == OK else 1)
