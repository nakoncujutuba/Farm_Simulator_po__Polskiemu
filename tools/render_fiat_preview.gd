extends SceneTree


func _initialize() -> void:
	var scene: PackedScene = load("res://main.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	for _frame in range(4):
		await process_frame
	game.main_menu.visible = false
	game.switch_vehicle_model("Fiat 126p")
	game.tractor_x = 1900.0
	game.farmer_x = game.tractor_x
	game.tractor_speed = 45.0 * game.KMH_TO_PIXELS
	game.wheelie_angle = 0.0
	game._place_world_immediately()
	game.camera.enabled = true
	game.camera.position_smoothing_enabled = false
	game.camera.zoom = Vector2(3.0, 3.0)
	game.camera.position = Vector2(game.tractor_x, game.terrain.height_at(game.tractor_x) - 65.0)
	for _frame in range(12):
		await process_frame
	var image := root.get_texture().get_image()
	var result := image.save_png("res://.godot/fiat_preview.png")
	print("FIAT_PREVIEW_OK" if result == OK else "FIAT_PREVIEW_FAILED")
	game.queue_free()
	for _frame in range(4):
		await process_frame
	quit(0 if result == OK else 1)
