extends SceneTree


func _initialize() -> void:
	var scene := load("res://main.tscn") as PackedScene
	var game = scene.instantiate()
	root.add_child(game)
	for _frame in range(6):
		await process_frame
	var menu := game.get_node_or_null("HUD/MainMenu")
	var result_splash := root.get_texture().get_image().save_png(
		"res://.godot/splash_preview.png"
	)
	if menu != null:
		menu._finish_splash()
		game.full_game_unlocked = false
		menu.visible = true
		menu.screen = "main"
		menu.refresh()
	await process_frame
	await process_frame
	var result_main := root.get_texture().get_image().save_png("res://.godot/menu_preview.png")
	if menu != null:
		menu.screen = "unlock"
		menu.refresh()
	await process_frame
	await process_frame
	var result_unlock := root.get_texture().get_image().save_png("res://.godot/unlock_preview.png")
	if menu != null:
		menu.screen = "settings"
		menu.refresh()
	await process_frame
	await process_frame
	var result_settings := root.get_texture().get_image().save_png("res://.godot/settings_preview.png")
	var result := (
		OK
		if (
			result_splash == OK and result_main == OK
			and result_unlock == OK and result_settings == OK
		)
		else FAILED
	)
	print("GODOT_MENU_PREVIEW_OK" if result == OK else "GODOT_MENU_PREVIEW_FAILED")
	game.queue_free()
	await process_frame
	await process_frame
	quit(0 if result == OK else 1)
