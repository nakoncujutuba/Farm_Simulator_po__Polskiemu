extends Control

enum Weather { CLEAR, MODERATE, CLOUDY, VERY_CLOUDY }

var weather := Weather.CLEAR
var previous_weather := -1
var wind_speed := 18.0
var clouds: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var mobile_mode := false
var update_clock := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func configure(seed_value: int, excluded_weather: int = -1) -> void:
	rng.seed = seed_value * 1297 + 73
	previous_weather = excluded_weather
	var candidates: Array[int] = [Weather.CLEAR, Weather.MODERATE, Weather.CLOUDY, Weather.VERY_CLOUDY]
	if excluded_weather in candidates:
		candidates.erase(excluded_weather)
	weather = candidates[rng.randi_range(0, candidates.size() - 1)]
	wind_speed = rng.randf_range(12.0, 27.0)
	_create_clouds()


func set_mobile_mode(enabled: bool) -> void:
	mobile_mode = enabled
	update_clock = 0.0


func _create_clouds() -> void:
	clouds.clear()
	# Liczby są już o około 30% niższe od pierwotnego systemu Windows.
	var counts: Array[int] = [4, 6, 10, 14]
	var dark_ratio: Array[float] = [0.05, 0.20, 0.48, 0.76]
	for index in range(counts[weather]):
		clouds.append({
			"x": rng.randf_range(-180.0, 1460.0),
			"y": rng.randf_range(52.0, 305.0),
			"scale": rng.randf_range(0.65, 1.42),
			"dark": rng.randf() < dark_ratio[weather],
			"shape": rng.randi_range(0, 5),
			"speed": rng.randf_range(0.72, 1.28)
		})
	queue_redraw()


func _process(delta: float) -> void:
	update_clock += delta
	var update_interval := 0.05 if mobile_mode else 0.0
	if update_interval > 0.0 and update_clock < update_interval:
		return
	var movement_delta := update_clock
	update_clock = 0.0
	for cloud in clouds:
		cloud.x = float(cloud.x) + wind_speed * float(cloud.speed) * movement_delta
		var width := 230.0 * float(cloud.scale)
		if float(cloud.x) > size.x + width:
			cloud.x = -width - rng.randf_range(30.0, 270.0)
			cloud.y = rng.randf_range(52.0, 305.0)
	queue_redraw()


func _draw() -> void:
	for cloud in clouds:
		_draw_cloud(cloud)


func _draw_cloud(cloud: Dictionary) -> void:
	var origin := Vector2(float(cloud.x), float(cloud.y))
	var scale_value := float(cloud.scale)
	var dark := bool(cloud.dark)
	var body := Color("#6f7d8c") if dark else Color("#edf4f8")
	var underside := Color("#424d5e") if dark else Color("#9fb3c2")
	var highlight := Color("#a9b4bf") if dark else Color.WHITE
	var phase := int(cloud.shape)
	var lower_centers := [
		Vector2(20, 27), Vector2(61, 33), Vector2(103, 28),
		Vector2(146, 34), Vector2(187, 27)
	]
	for center in lower_centers:
		draw_circle(origin + center * scale_value, (30.0 + float((phase + int(center.x)) % 6)) * scale_value, underside)
	var lobes := [
		Vector3(27, 15, 39), Vector3(65, -1, 48), Vector3(108, 2, 56),
		Vector3(151, 3, 43), Vector3(190, 17, 35)
	]
	for lobe in lobes:
		var center := origin + Vector2(lobe.x, lobe.y + float((phase % 3) * 2)) * scale_value
		draw_circle(center, lobe.z * scale_value, body)
	draw_circle(origin + Vector2(74, -13) * scale_value, 11.0 * scale_value, highlight)


func weather_name(polish := true) -> String:
	var names_pl := ["pogodnie", "umiarkowanie", "pochmurno", "bardzo pochmurno"]
	var names_en := ["clear", "moderate", "cloudy", "very cloudy"]
	return (names_pl if polish else names_en)[weather]


func shadow_strength() -> float:
	var base: Array[float] = [0.0, 0.05, 0.13, 0.22]
	var sun_center := Vector2(1040.0, 105.0)
	var crossing := 0.0
	for cloud in clouds:
		var cloud_center := Vector2(
			float(cloud.x) + 104.0 * float(cloud.scale),
			float(cloud.y) + 12.0 * float(cloud.scale)
		)
		var reach := 112.0 * float(cloud.scale)
		if cloud_center.distance_to(sun_center) <= reach:
			crossing = maxf(crossing, 0.34 if bool(cloud.dark) else 0.20)
	return clampf(base[weather] + crossing, 0.0, 1.0)
