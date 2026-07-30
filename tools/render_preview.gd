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
	game.tractor_x = 4950.0
	game.farmer_x = game.tractor_x
	game.tractor_speed = 18.0 * game.KMH_TO_PIXELS
	for index in range(game.trailer_cargo.size()):
		game.trailer_attached[index] = true
		game.trailer_cargo[index] = 1.0
		game.trailers[index].set_load_fraction(1.0)
		game.trailer_xs[index] = game.tractor_x
		for chain_index in range(index + 1):
			game.trailer_xs[index] -= game._current_coupling_distance(chain_index)
	game._place_world_immediately()
	game.camera.position_smoothing_enabled = false
	game.camera.position = Vector2(game.tractor_x, game.terrain.height_at(game.tractor_x) - 65.0)
	await process_frame
	await process_frame
	var viewport := root
	var image := viewport.get_texture().get_image()
	var result := image.save_png("res://.godot/preview.png")
	if result != OK:
		push_error("Nie udało się zapisać podglądu: %s" % result)
		quit(1)
		return
	print("GODOT_PREVIEW_OK")
	game.queue_free()
	await process_frame
	await process_frame
	quit()
