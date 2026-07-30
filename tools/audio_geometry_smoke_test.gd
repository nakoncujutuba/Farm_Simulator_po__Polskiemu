extends SceneTree


func _fail(message: String) -> void:
	push_error(message)
	quit(1)


func _initialize() -> void:
	var scene: PackedScene = load("res://main.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	for _frame in range(4):
		await process_frame

	game.switch_vehicle_model("Ursus C-330")
	game._place_world_immediately()
	var audio = game.audio_manager
	if audio.background.stream == null:
		_fail("Brak strumienia Background_sound.")
		return
	if audio.engine.stream == null or audio.current_engine_path != audio.ENGINE_FALLBACK:
		_fail("Silnik nie używa awaryjnego dźwięku C-330.")
		return
	audio.set_vehicle_engine("res://brakujacy_dzwiek.wav")
	if audio.current_engine_path != audio.ENGINE_FALLBACK:
		_fail("Brakujący dźwięk pojazdu nie przełącza się na C-330.")
		return
	audio.activate_audio()
	if not audio.background.playing or not audio.engine.playing:
		_fail("Tło lub silnik nie wystartowały po aktywacji audio.")
		return
	if not audio.background.stream is AudioStreamOggVorbis:
		_fail("Tło nie korzysta ze znormalizowanego OGG.")
		return
	if not audio.engine.stream is AudioStreamOggVorbis:
		_fail("Silnik nie korzysta ze znormalizowanego OGG.")
		return
	game.switch_vehicle_model("Fiat 126p")
	if (
		audio.current_engine_path != "res://assets/audio/engine/fiat_126p.ogg"
		or not audio.engine.stream is AudioStreamOggVorbis
	):
		_fail("Fiat 126p nie korzysta z własnego dźwięku silnika OGG.")
		return
	audio.update_audio(100.0, 100.0, 0.0, false, true)
	if audio.engine.pitch_scale < 1.54:
		_fail("Dźwięk Fiata nie przyspiesza wyraźnie wraz z jazdą.")
		return
	game.switch_vehicle_model("Autosan H9-21")
	if (
		audio.current_engine_path != "res://assets/audio/engine/autosan_h9_21.ogg"
		or not audio.engine.stream is AudioStreamOggVorbis
	):
		_fail("Autosan H9-21 nie korzysta z własnego dźwięku silnika OGG.")
		return
	audio.update_audio(88.0, 88.0, 0.0, false, true)
	if audio.engine.pitch_scale < 1.44:
		_fail("Dźwięk Autosana nie przyspiesza wyraźnie wraz z jazdą.")
		return
	game.switch_vehicle_model("Ursus C-330")

	var exhaust: Vector2 = game.tractor.exhaust_offset()
	if exhaust.distance_to(Vector2(24.3, -78.4)) > 0.6:
		_fail("Wylot dymu C-330 ma błędną pozycję: %s" % exhaust)
		return
	var clearance: float = game.tractor.ground_clearance()
	if clearance < 20.0 or clearance > 28.0:
		_fail("Błędny prześwit C-330: %.2f" % clearance)
		return
	var pose: Vector2 = game._ground_pose(game.tractor_x, game.tractor)
	var axle_average: float = (
		game.terrain.height_at(game.tractor_x + game.tractor.back_axle_offset())
		+ game.terrain.height_at(game.tractor_x + game.tractor.front_axle_offset())
	) * 0.5
	if absf(pose.x + clearance - axle_average) > 0.05:
		_fail("Koła C-330 nie są zakotwiczone do terenu.")
		return

	var unit = game.trailers[0]
	unit.set_load_fraction(1.0)
	var used: Rect2i = unit.cargo_sprite.texture.get_image().get_used_rect()
	var texture_size: Vector2 = unit.cargo_sprite.texture.get_size()
	var content_center_x: float = unit.cargo_sprite.position.x + (
		used.position.x + used.size.x * 0.5 - texture_size.x * 0.5
	) * unit.cargo_sprite.scale.x
	var body_left: float = (
		unit.body_sprite.position.x
		- unit.body_sprite.texture.get_width() * unit.body_sprite.scale.x * 0.5
	)
	var expected_cargo_center: float = body_left + (
		float(unit.model_data.cargo_bed_left) + float(unit.model_data.cargo_bed_right)
	) * 0.5 * unit.body_sprite.scale.x
	if absf(content_center_x - expected_cargo_center) > 0.1:
		_fail("Zboże jest przesunięte względem burty.")
		return
	var target_width: float = unit.body_sprite.texture.get_width() * unit.body_sprite.scale.x
	for progress in [0.1, 0.3, 0.5, 0.7, 0.9]:
		unit.show_action_visual("loading", progress)
		var loading_used: Rect2i = unit.action_sprite.texture.get_image().get_used_rect()
		var frame_width: float = loading_used.size.x * unit.action_sprite.scale.x
		if absf(frame_width - target_width) > 0.1:
			_fail("Klatka ładowania zmienia wielkość przyczepy: %.2f / %.2f" % [
				frame_width, target_width
			])
			return
	unit.show_action_visual("unloading", 0.29)
	var unload_path := String(unit.action_sprite.texture.resource_path)
	var unload_used: Rect2i = unit.action_sprite.texture.get_image().get_used_rect()
	var unload_width: float = unload_used.size.x * unit.action_sprite.scale.x
	if "trzytonowka_f_05" not in unload_path:
		_fail("Test nie trafił na problematyczną klatkę rozładunku.")
		return
	if absf(unload_width - target_width) > 0.1:
		_fail("Klatka rozładunku f_05 nadal jest miniaturką: %.2f / %.2f" % [
			unload_width, target_width
		])
		return
	unit.clear_action_visual(1.0)

	print("AUDIO_GEOMETRY_OK: audio, fallback C-330, rura, koła, cargo oraz równe klatki ładowania i rozładunku.")
	game.queue_free()
	await process_frame
	quit()
