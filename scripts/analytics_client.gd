extends Node

## Anonimowy licznik gry. Nie pobiera identyfikatora sprzętu ani danych gracza.
## Losowy identyfikator instalacji powstaje dopiero po włączeniu licznika.

const CONFIG_PATH := "res://data/analytics_config.json"
const INSTALL_PATH := "user://farm_simulator_xdd_analytics.cfg"
const MAX_PENDING_EVENTS := 8

var enabled := false
var endpoint := ""
var project_key := ""
var build_version := "godot-dev"
var install_id := ""
var session_id := ""
var platform_name := "unknown"
var install_reported := false
var user_enabled := true
var pending_events: Array[Dictionary] = []
var current_event: Dictionary = {}
var request: HTTPRequest
var request_busy := false


func _ready() -> void:
	request = HTTPRequest.new()
	request.name = "CounterRequest"
	request.timeout = 8.0
	request.request_completed.connect(_on_request_completed)
	add_child(request)
	# Automatyczne testy i eksport headless nie są prawdziwymi graczami.
	if DisplayServer.get_name() == "headless":
		return
	_load_public_config()
	if not _server_is_configured():
		return
	_load_or_create_installation()
	if not user_enabled:
		return
	session_id = _random_id()
	platform_name = _detect_platform()
	if not install_reported:
		_queue_event("install")
	_queue_event("session")


func is_configured() -> bool:
	return _server_is_configured() and user_enabled


func _server_is_configured() -> bool:
	return enabled and endpoint.begins_with("https://") and not project_key.is_empty()


func track_play() -> void:
	if is_configured():
		_queue_event("play")


func configuration_status() -> String:
	if not enabled:
		return "disabled"
	if endpoint.is_empty():
		return "missing_endpoint"
	if project_key.is_empty():
		return "missing_project_key"
	if not user_enabled:
		return "opted_out"
	return "ready"


func set_user_enabled(value: bool) -> void:
	user_enabled = value
	if not value:
		pending_events.clear()
		_save_installation()
		return
	if not _server_is_configured():
		return
	if install_id.is_empty():
		_load_or_create_installation()
	if session_id.is_empty():
		session_id = _random_id()
	if platform_name == "unknown":
		platform_name = _detect_platform()
	_save_installation()
	if not install_reported:
		_queue_event("install")
	_queue_event("session")


func _load_public_config() -> void:
	if not FileAccess.file_exists(CONFIG_PATH):
		return
	var file := FileAccess.open(CONFIG_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		return
	var config := parsed as Dictionary
	enabled = bool(config.get("enabled", false))
	endpoint = String(config.get("endpoint", "")).strip_edges().trim_suffix("/")
	project_key = String(config.get("project_key", "")).strip_edges()
	build_version = String(config.get("build", build_version)).strip_edges()


func _load_or_create_installation() -> void:
	var config := ConfigFile.new()
	if config.load(INSTALL_PATH) == OK:
		install_id = String(config.get_value("analytics", "install_id", ""))
		install_reported = bool(
			config.get_value("analytics", "install_reported", false)
		)
		user_enabled = bool(
			config.get_value("analytics", "user_enabled", true)
		)
	if install_id.length() < 24:
		install_id = _random_id()
		install_reported = false
		_save_installation()


func _save_installation() -> void:
	var config := ConfigFile.new()
	config.set_value("analytics", "install_id", install_id)
	config.set_value("analytics", "install_reported", install_reported)
	config.set_value("analytics", "user_enabled", user_enabled)
	config.save(INSTALL_PATH)


func _random_id() -> String:
	return Crypto.new().generate_random_bytes(16).hex_encode()


func _detect_platform() -> String:
	if OS.has_feature("web"):
		return "web"
	if OS.has_feature("android"):
		return "android"
	if OS.has_feature("windows"):
		return "windows"
	if OS.has_feature("linux"):
		return "linux"
	return OS.get_name().to_lower()


func _queue_event(kind: String) -> void:
	if pending_events.size() >= MAX_PENDING_EVENTS:
		return
	pending_events.append({
		"event": kind,
		"event_id": _random_id(),
		"install_id": install_id,
		"session_id": session_id,
		"platform": platform_name,
		"build": build_version,
		"project_key": project_key,
	})
	_send_next()


func _send_next() -> void:
	if request_busy or pending_events.is_empty() or not is_configured():
		return
	current_event = pending_events.pop_front()
	request_busy = true
	var error := request.request(
		endpoint + "/event",
		["Content-Type: application/json"],
		HTTPClient.METHOD_POST,
		JSON.stringify(current_event)
	)
	if error != OK:
		request_busy = false
		current_event = {}
		call_deferred("_send_next")


func _on_request_completed(
	_result: int,
	response_code: int,
	_headers: PackedStringArray,
	_body: PackedByteArray
) -> void:
	if (
		response_code >= 200
		and response_code < 300
		and String(current_event.get("event", "")) == "install"
	):
		install_reported = true
		_save_installation()
	request_busy = false
	current_event = {}
	call_deferred("_send_next")
