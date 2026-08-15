extends Node

const ENGINE_FALLBACK := "res://assets/audio/engine/c330.ogg"
const BACKGROUND_PATH := "res://assets/audio/ambient/background.ogg"
# OGG są już znormalizowane. Suwaki poniżej odpowiadają faktycznemu miksowi.
const SOURCE_COMPENSATION_DB := 0.0
const BACKGROUND_LEVEL := 0.30
const ENGINE_LEVEL_SCALE := 0.70
const MASTER_LEVEL_SCALE := 0.70

var background: AudioStreamPlayer
var engine: AudioStreamPlayer
var radio: AudioStreamPlayer
var radio_tracks: Array[String] = []
var radio_index := -1
var radio_enabled := false
var r_was_down := false
var audio_activated := false
var web_audio_retry_queued := false
var current_engine_path := ""
var engine_pitch_idle := 0.72
var engine_pitch_range := 0.42
var engine_hill_pitch := 0.22
var engine_pitch_max := 1.55


func _ready() -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		# Jedno globalne ściszenie obejmuje otoczenie, silniki, radio i dialogi.
		# Ustawiamy wartość bezwzględną, więc ponowne uruchomienie jej nie mnoży.
		AudioServer.set_bus_volume_db(
			master_bus, linear_to_db(MASTER_LEVEL_SCALE)
		)
	background = AudioStreamPlayer.new()
	background.name = "Background"
	add_child(background)
	engine = AudioStreamPlayer.new()
	engine.name = "Engine"
	add_child(engine)
	radio = AudioStreamPlayer.new()
	radio.name = "Radio"
	add_child(radio)
	_load_audio()
	if not OS.has_feature("web"):
		activate_audio()


func _load_audio() -> void:
	if ResourceLoader.exists(BACKGROUND_PATH):
		background.stream = load(BACKGROUND_PATH)
		_enable_loop(background.stream)
		# 50% ciszej od wcześniejszego miksu 60%.
		background.volume_db = linear_to_db(BACKGROUND_LEVEL) + SOURCE_COMPENSATION_DB
	set_vehicle_engine("")
	var directory := DirAccess.open("res://assets/audio/radio")
	if directory != null:
		directory.list_dir_begin()
		var file_name := directory.get_next()
		while not file_name.is_empty():
			if not directory.current_is_dir() and file_name.to_lower().ends_with(".ogg"):
				radio_tracks.append("res://assets/audio/radio/" + file_name)
			file_name = directory.get_next()
		directory.list_dir_end()
	radio_tracks.sort()


func activate_audio() -> void:
	_resume_web_audio_context()
	audio_activated = true
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		AudioServer.set_bus_mute(master_bus, false)
	_ensure_active_players()
	if OS.has_feature("web") and not web_audio_retry_queued:
		web_audio_retry_queued = true
		get_tree().create_timer(0.20).timeout.connect(_retry_web_audio)


func _ensure_active_players() -> void:
	if background.stream != null and not background.playing:
		background.play()
	if engine.stream != null and not engine.playing:
		engine.play()


func _retry_web_audio() -> void:
	web_audio_retry_queued = false
	if not audio_activated:
		return
	_resume_web_audio_context()
	_ensure_active_players()


func _resume_web_audio_context() -> void:
	if not OS.has_feature("web"):
		return
	# Mobilne Safari/Chrome potrafią pozostawić WebAudio w stanie "suspended"
	# nawet po kliknięciu przycisku Godota. Wywołanie wykonywane bezpośrednio
	# podczas zdarzenia dotykowego odblokowuje kontekst utworzony przez silnik.
	JavaScriptBridge.eval(
		"""
		(function () {
			if (typeof _godot_audio_resume === "function") {
				_godot_audio_resume();
			} else if (
				typeof GodotAudio !== "undefined"
				&& GodotAudio.ctx
				&& GodotAudio.ctx.state !== "running"
			) {
				GodotAudio.ctx.resume().catch(function () {});
			}
		})();
		""",
		true
	)


func configure_vehicle(vehicle_data: Dictionary) -> void:
	engine_pitch_idle = float(vehicle_data.get("engine_pitch_idle", 0.72))
	engine_pitch_range = float(vehicle_data.get("engine_pitch_range", 0.42))
	engine_hill_pitch = float(vehicle_data.get("engine_hill_pitch", 0.22))
	engine_pitch_max = float(vehicle_data.get("engine_pitch_max", 1.55))
	set_vehicle_engine(String(vehicle_data.get("engine_sound", "")))


func set_vehicle_engine(requested_path: String) -> void:
	var selected_path := requested_path
	if selected_path.is_empty() or not ResourceLoader.exists(selected_path):
		selected_path = ENGINE_FALLBACK
	if selected_path == current_engine_path and engine.stream != null:
		return
	current_engine_path = selected_path
	if ResourceLoader.exists(selected_path):
		engine.stream = load(selected_path)
		_enable_loop(engine.stream)
		engine.volume_db = linear_to_db(0.52 * ENGINE_LEVEL_SCALE) + SOURCE_COMPENSATION_DB
		if audio_activated:
			engine.play()


func _enable_loop(stream: AudioStream) -> void:
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	elif stream is AudioStreamOggVorbis:
		stream.loop = true


func update_audio(speed_kmh: float, max_speed: float, hill_load: float, slipping: bool, in_vehicle: bool) -> void:
	if audio_activated and background.stream != null and not background.playing:
		background.play()
	var r_down := Input.is_key_pressed(KEY_R)
	if r_down and not r_was_down:
		toggle_radio()
	r_was_down = r_down
	if radio_enabled and not radio.playing and not radio_tracks.is_empty():
		_play_next_radio_track()
	if engine.stream != null:
		var speed_ratio := clampf(speed_kmh / maxf(1.0, max_speed), 0.0, 1.0)
		var pitch := (
			engine_pitch_idle
			+ speed_ratio * engine_pitch_range
			+ clampf(hill_load, 0.0, 1.0) * engine_hill_pitch
		)
		if slipping:
			pitch *= 1.2
		engine.pitch_scale = clampf(pitch, 0.65, engine_pitch_max)
		var engine_level := 0.62 if hill_load > 0.05 else 0.52
		engine.volume_db = (
			linear_to_db(
				(engine_level if in_vehicle else engine_level * 0.56)
				* ENGINE_LEVEL_SCALE
			)
			+ SOURCE_COMPENSATION_DB
		)
		if audio_activated and in_vehicle and not engine.playing:
			engine.play()


func toggle_radio() -> void:
	if radio_tracks.is_empty():
		return
	if radio_enabled:
		radio_enabled = false
		radio.stop()
	else:
		radio_enabled = true
		_play_next_radio_track()


func ensure_radio_on() -> void:
	if radio_tracks.is_empty():
		return
	if not radio_enabled:
		radio_enabled = true
		_play_next_radio_track()
	elif not radio.playing:
		_play_next_radio_track()


func _play_next_radio_track() -> void:
	radio_index = posmod(radio_index + 1, radio_tracks.size())
	radio.stream = load(radio_tracks[radio_index])
	# Ten sam miks co w stabilnej wersji Windows: radio gra na 21%.
	radio.volume_db = linear_to_db(0.21)
	radio.play()


func radio_status() -> String:
	if not radio_enabled:
		return "wyłączone"
	if radio_index < 0 or radio_index >= radio_tracks.size():
		return "włączone"
	return radio_tracks[radio_index].get_file().get_basename()


func _exit_tree() -> void:
	# Zatrzymanie dekoderów przed zamknięciem zapobiega pozostawianiu
	# zasobów OGG w pamięci przy wyjściu z gry lub testu.
	for player in [background, engine, radio]:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
