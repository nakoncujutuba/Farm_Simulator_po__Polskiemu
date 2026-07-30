extends SceneTree

const AudioManagerScript := preload("res://scripts/audio_manager.gd")


func _initialize() -> void:
	var manager = AudioManagerScript.new()
	root.add_child(manager)
	await process_frame
	manager.activate_audio()
	var master := AudioServer.get_bus_index("Master")
	print("MASTER_INDEX=", master)
	print("MASTER_MUTE=", AudioServer.is_bus_mute(master))
	print("MASTER_DB=", AudioServer.get_bus_volume_db(master))
	print("BACKGROUND_STREAM=", manager.background.stream)
	print("ENGINE_STREAM=", manager.engine.stream)
	print("BACKGROUND_DB=", manager.background.volume_db)
	print("ENGINE_DB=", manager.engine.volume_db)
	for _frame in range(120):
		await process_frame
	print("BACKGROUND_PLAYING=", manager.background.playing)
	print("ENGINE_PLAYING=", manager.engine.playing)
	print("BACKGROUND_POS=", manager.background.get_playback_position())
	print("ENGINE_POS=", manager.engine.get_playback_position())
	manager.queue_free()
	for _frame in range(4):
		await process_frame
	quit()
