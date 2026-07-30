extends SceneTree


func _initialize() -> void:
	var scene := load("res://main.tscn") as PackedScene
	var game = scene.instantiate()
	root.add_child(game)
	for _frame in range(5):
		await process_frame

	game.main_menu.visible = false
	game.player_in_tractor = true
	game.switch_vehicle_model("Ursus C-330")
	game.tractor_x = game.START_X
	game.farmer_x = game.tractor_x
	game.tractor_speed = 0.0
	game.touch_controls.touch_capable = true
	game._place_world_immediately()
	game.camera.enabled = true
	game.camera.position_smoothing_enabled = false
	game.camera.zoom = Vector2.ONE * game.CAMERA_ZOOM_SCALE
	game.camera.position = Vector2(
		game.FARM_CAMERA_CENTER_X, game.terrain.height_at(game.START_X) - 30.0
	)
	game.delivery_state = "active"
	game.delivery_time = 38.4
	game._update_hud()
	for _frame in range(10):
		await process_frame
	var result_game := root.get_texture().get_image().save_png("res://.godot/ui_gameplay_preview.png")

	game.switch_vehicle_model("Zetor 7245")
	game._place_world_immediately()
	game.camera.position = Vector2(
		game.FARM_CAMERA_CENTER_X, game.terrain.height_at(game.START_X) - 30.0
	)
	for _frame in range(10):
		await process_frame
	var result_hitch := root.get_texture().get_image().save_png(
		"res://.godot/zetor_hitch_preview.png"
	)
	game.drink_quote_label.text = "Jak se z rana jabola nie opracuje, to mi dzień wolniej zlatuje."
	game._fit_plain_chat_panel(
		game.drink_quote_panel, game.drink_quote_label,
		game.drink_quote_label.text, 620.0, 300.0, 16
	)
	game.drink_quote_panel.visible = true
	game.drink_quote_clock = 10.0
	game._update_drink_bubble_position()
	for _frame in range(4):
		await process_frame
	var result_chat := root.get_texture().get_image().save_png(
		"res://.godot/chat_bubble_preview.png"
	)
	game.drink_quote_panel.visible = false
	game._show_baba_dialogue_line(
		"BABA",
		"Chłopie aleś ty najebany, gdzie jedzie?",
		0, true
	)
	for _frame in range(4):
		await process_frame
	var result_baba_dialogue := root.get_texture().get_image().save_png(
		"res://.godot/baba_dialogue_preview.png"
	)
	game.baba_dialogue_panel.visible = false
	game.baba_choice_panel.visible = true
	game.baba_choice_background.visible = true
	game._position_baba_choice_panel()
	for _frame in range(4):
		await process_frame
	var result_baba_choice := root.get_texture().get_image().save_png(
		"res://.godot/baba_choice_preview.png"
	)
	game.baba_choice_panel.visible = false
	game.baba_choice_background.visible = false
	game.delivery_state = "idle"

	var shop_x: float = game.scenery.shop_positions[0]
	game.tractor_x = game.roadside_npcs.girl_xs[0]
	game.farmer_x = game.tractor_x
	for _step in range(210):
		game.roadside_npcs._update_girls(1.0 / 60.0)
	game.tractor_x = shop_x - 30.0
	game.farmer_x = game.tractor_x
	game.roadside_npcs.mietek_shop = 0
	for _step in range(7):
		game.roadside_npcs._update_mietek(0.19)
	game._place_world_immediately()
	game.camera.position = Vector2(shop_x, game.terrain.height_at(shop_x) - 40.0)
	for _frame in range(10):
		await process_frame
	var result_shopkeeper := root.get_texture().get_image().save_png("res://.godot/ui_shopkeeper_preview.png")

	game.shop_ui.open_shop(false)
	for _frame in range(24):
		await process_frame
	var result_shop := root.get_texture().get_image().save_png("res://.godot/vehicle_shop_preview.png")
	game.shop_ui._set_category("trailer")
	for _frame in range(24):
		await process_frame
	var result_trailers := root.get_texture().get_image().save_png("res://.godot/trailer_shop_preview.png")

	var ok := (
		result_game == OK and result_hitch == OK and result_chat == OK
		and result_baba_dialogue == OK and result_baba_choice == OK
		and result_shopkeeper == OK
		and result_shop == OK and result_trailers == OK
	)
	print("UI_PREVIEWS_OK" if ok else "UI_PREVIEWS_FAILED")
	game.queue_free()
	for _frame in range(4):
		await process_frame
	quit(0 if ok else 1)
