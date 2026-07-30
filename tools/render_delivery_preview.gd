extends SceneTree


func _initialize() -> void:
	var scene := load("res://main.tscn") as PackedScene
	var game = scene.instantiate()
	root.add_child(game)
	for _frame in range(5):
		await process_frame
	game.main_menu.visible = false
	game.player_in_tractor = true
	for index in range(game.trailer_attached.size()):
		game.trailer_attached[index] = index == 0
		game.trailer_cargo[index] = 1.0 if index == 0 else 0.0
	game.delivery_state = "arrived"
	game.delivery_time = 42.5
	game.pending_delivery_fraction = 1.0
	game._complete_delivery_sale()
	game._update_delivery_celebration(0.8)
	for _frame in range(8):
		await process_frame
	var result := root.get_texture().get_image().save_png("res://.godot/delivery_preview.png")
	print("DELIVERY_PREVIEW_OK" if result == OK else "DELIVERY_PREVIEW_FAILED")
	game.queue_free()
	for _frame in range(4):
		await process_frame
	quit(0 if result == OK else 1)
