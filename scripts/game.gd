extends Node2D

const RouteTerrainScript := preload("res://scripts/terrain.gd")
const LayeredVehicleScript := preload("res://scripts/layered_vehicle.gd")
const LayeredTrailerScript := preload("res://scripts/layered_trailer.gd")
const DrunkFarmerScript := preload("res://scripts/farmer.gd")
const WorldSceneryScript := preload("res://scripts/world_scenery.gd")
const ForegroundSceneryScript := preload("res://scripts/foreground_scenery.gd")
const GameSkyScript := preload("res://scripts/sky.gd")
const VehicleCatalogScript := preload("res://scripts/vehicle_catalog.gd")
const RouteActorsScript := preload("res://scripts/route_actors.gd")
const AlcoholSystemScript := preload("res://scripts/alcohol_system.gd")
const NeedsHudScript := preload("res://scripts/needs_hud.gd")
const ShopUiScript := preload("res://scripts/shop_ui.gd")
const DeliveryHudScript := preload("res://scripts/delivery_hud.gd")
const WeatherScript := preload("res://scripts/weather.gd")
const AudioManagerScript := preload("res://scripts/audio_manager.gd")
const TractorSmokeScript := preload("res://scripts/tractor_smoke.gd")
const DashboardScript := preload("res://scripts/dashboard.gd")
const RoadsideNpcsScript := preload("res://scripts/roadside_npcs.gd")
const TouchControlsScript := preload("res://scripts/touch_controls.gd")
const MainMenuScript := preload("res://scripts/main_menu.gd")
const TreeWindScript := preload("res://scripts/tree_wind.gd")
const AnalyticsClientScript := preload("res://scripts/analytics_client.gd")
const StripclubInteriorScript := preload("res://scripts/stripclub_interior.gd")

const START_X := 130.0
const MAX_SPEED_KMH := 35.0
const KMH_TO_PIXELS := 6.0
const MAX_SPEED_PX := MAX_SPEED_KMH * KMH_TO_PIXELS
const CAMERA_ZOOM_SCALE := 0.92
const FARM_CAMERA_CENTER_X := 340.0
const HUD_PANEL_SIZE := Vector2(956.0, 62.0)
const CHAT_BACKGROUND := Color(0.035, 0.055, 0.03, 0.95)
const CHAT_TEXT := Color("#e6eec1")
const FARMER_SPEED := 84.0
const FARMER_JUMP_SPEED := 275.0
const FARMER_GRAVITY := 620.0
const TRAILER_DISTANCE := 190.0
const MAX_ACTIVE_TRAILERS := 3
const FULL_GAME_CODE := "bimber"
const BASE_HORSEPOWER := 300.0
const BASE_MAX_PULL_TONS := 9.0
const TRIP_SPEED_BONUS_PER_10_HP := 0.5
const MAX_REFERENCE_CLIMB_GRADE := 0.16
const STEEP_CLIMB_GRADE := 0.075
const FARMER_DIALOGUE_VOLUME_DB := -0.91515 # 90%
const BABA_DIALOGUE_VOLUME_DB := -6.93575 # 90% * 50%
const FARM_SHOP_LEFT_X := -280.0
const FARM_SHOP_RIGHT_X := 510.0
const SALE_X := RouteTerrainScript.WORLD_WIDTH - 100.0

var terrain
var tractor
var trailer
var trailers: Array = []
var trailer_xs: Array[float] = []
var trailer_cargo: Array[float] = []
var trailer_attached: Array[bool] = []
var farmer
var camera: Camera2D
var scenery
var foreground_scenery
var background_tree_wind
var foreground_tree_wind
var sky
var route_actors
var alcohol
var needs_hud
var shop_ui
var delivery_hud
var weather
var weather_shadow: ColorRect
var audio_manager
var tractor_smoke
var dashboard
var roadside_npcs
var touch_controls
var main_menu
var analytics
var stripclub
var language := "PL"
var mobile_web_mode := false
var loaded_cargo_state: Array = []
var loaded_attached_state: Array = []
var loaded_trailer_x_state: Array = []
var saved_weather_type := -1
var saved_oil_temperature := 0.08
var road_trailer_attachment_explicit := false
var _touch_left := false
var _touch_right := false
var _touch_jump := false
var _touch_crouch := false
var current_vehicle_name := "Ursus C-330"
var current_vehicle_data: Dictionary
var full_game_unlocked := false
var trailer_names: Array[String] = []
var trailer_visual_ys: Array[float] = []
var trailer_visual_vys: Array[float] = []
var trailer_visual_angles: Array[float] = []
var trailer_visual_ang_vels: Array[float] = []

var tractor_x := START_X
var tractor_speed := 0.0
var tractor_visual_y := 0.0
var tractor_visual_vy := 0.0
var tractor_visual_angle := 0.0
var tractor_visual_ang_vel := 0.0
var vehicle_pose_initialized := false
var player_in_tractor := true
var farmer_x := START_X
var farmer_y := 0.0
var farmer_vy := 0.0
var e_was_down := false
var l_was_down := false
var o_was_down := false
var k_was_down := false
var p_was_down := false
var f_was_down := false
var escape_was_down := false
var long_rope_enabled := false
var cargo_action := ""
var cargo_action_clock := 0.0
var cargo_action_index := 0
var overloaded_climb_clock := 0.0
var rollback_clock := 0.0
var breakthrough_clock := 0.0
var wheel_slip_clock := 0.0
var wheel_slip_cooldown := 0.8
var wheelie_angle := 0.0
var physics_rng := RandomNumberGenerator.new()
var velocity_label: Label
var state_label: Label
var seed_label: Label
var cargo_label: Label
var money_label: Label
var time_label: Label
var power_label: Label
var weather_label: Label
var fps_label: Label
var controls_label: Label
var action_label: Label
var drink_notice_label: Label
var drink_quote_panel: ColorRect
var drink_quote_label: Label
var drink_quote_clock := 0.0
var drink_notice_clock := 0.0
var dialogue_audio: AudioStreamPlayer
var baba_dialogue_panel: ColorRect
var baba_dialogue_speaker: Label
var baba_dialogue_text: Label
var baba_choice_background: ColorRect
var baba_choice_panel: VBoxContainer
var baba_dialogue_state := -1
var baba_dialogue_clock := 0.0
var baba_choice_index := 0
var dialogue_up_was_down := false
var dialogue_down_was_down := false
var dialogue_enter_was_down := false
var delivery_state := "idle"
var delivery_time := 0.0
var delivery_countdown := 0.0
var delivery_arrived := false
var pending_delivery_fraction := 0.0
var best_delivery_time := INF
var celebration_clock := 0.0
var celebration_active := false
var celebration_second_voice_played := false
var delivery_result_label: Label
var delivery_result_panel: ColorRect
var sale_bubble_panel: ColorRect
var sale_bubble_label: Label
var delivery_armed_x := START_X
var delivery_start_notice_clock := 0.0
var delivery_stop_notice_clock := 0.0
var farm_drunkness_residual := false
var drunk_step_clock := 0.0
var drunk_steps_remaining := 0
var drunk_walk_input := 0
var drunk_walking_backward := false
var farmer_stumble_clock := 0.0
var idle_step_clock := 0.0
var idle_step_delay := 1.8
var idle_step_direction := 0
var passenger_comment_count := 0
var passenger_comment_delay := 12.0
var passenger_comment_clock := 0.0
var passenger_used_ids: Array[int] = []
var passenger_urgent_queue: Array[int] = []
var passenger_urgent_delay := 0.0
var passenger_bubble: ColorRect
var passenger_bubble_label: Label
var no_drive_first_played := false
var no_drive_attempt_was_down := false
var no_drive_text := "Pierdole, na trzeźwo nie jadę, bo jeszcze wypadek będzie B-)"
var no_drive_last_random := -1
var no_drive_voice_clock := 0.0
var hill_tip_shown := false
var hill_tip_clock := 0.0
var boundary_notice_clock := 0.0
var boundary_notice_text := ""
# Stabilna wersja Windows rozpoczyna nowy zapis z kwotą $500.
var money_cents := 50000
var animal_bonus_notice := 0.0
var purchased_tractors: Dictionary = {
	"Ursus C-330": true, "Fiat 126p": true, "Autosan H9-21": true
}
var tractor_trip_counts: Dictionary = {}
var purchased_trailer_counts: Dictionary = {"Trzytonowka_3t": 1}
var active_trailer_names: Array[String] = ["Trzytonowka_3t"]
var save_path := "user://farm_simulator_xdd_save.cfg"
var license_path := "user://farm_simulator_xdd_license.cfg"


func _ready() -> void:
	mobile_web_mode = _detect_mobile_runtime()
	if mobile_web_mode:
		# 30 kroków fizyki wystarcza dla dwuwymiarowej jazdy, a telefon nie
		# liczy już dwóch kosztownych aktualizacji pomiędzy klatkami obrazu.
		Engine.physics_ticks_per_second = 30
		Engine.max_physics_steps_per_frame = 2
		Engine.max_fps = 30
	if OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)
	analytics = AnalyticsClientScript.new()
	analytics.name = "Analytics"
	add_child(analytics)
	terrain = RouteTerrainScript.new()
	terrain.name = "Terrain"
	terrain.z_index = -20
	add_child(terrain)

	scenery = WorldSceneryScript.new()
	scenery.name = "Scenery"
	scenery.z_index = -10
	add_child(scenery)
	scenery.configure(terrain, terrain.world_seed)

	route_actors = RouteActorsScript.new()
	route_actors.name = "RouteActors"
	route_actors.z_index = 2
	route_actors.configure(self, terrain, scenery.shop_positions)
	add_child(route_actors)
	roadside_npcs = RoadsideNpcsScript.new()
	roadside_npcs.name = "RoadsideNpcs"
	roadside_npcs.configure(self, terrain, scenery.shop_positions, scenery.shop_types, terrain.world_seed)
	add_child(roadside_npcs)

	physics_rng.seed = terrain.world_seed * 811 + 330
	alcohol = AlcoholSystemScript.new()
	_load_license_state()
	_load_save()
	_apply_demo_catalog_limits()
	current_vehicle_data = VehicleCatalogScript.tractor(current_vehicle_name)
	for active_name in active_trailer_names:
		add_trailer(active_name)
	for index in range(mini(trailers.size(), loaded_cargo_state.size())):
		trailer_cargo[index] = clampf(float(loaded_cargo_state[index]), 0.0, 1.0)
		trailers[index].set_load_fraction(trailer_cargo[index])
	for index in range(mini(trailers.size(), loaded_attached_state.size())):
		trailer_attached[index] = bool(loaded_attached_state[index])
	for index in range(mini(trailers.size(), loaded_trailer_x_state.size())):
		trailer_xs[index] = clampf(
			float(loaded_trailer_x_state[index]), FARM_SHOP_LEFT_X, SALE_X
		)
	if current_vehicle_name in ["Fiat 126p", "Autosan H9-21"] and not road_trailer_attachment_explicit:
		for index in range(trailer_attached.size()):
			trailer_attached[index] = false
	trailer = trailers[0] if not trailers.is_empty() else null

	farmer = DrunkFarmerScript.new()
	farmer.name = "Farmer"
	add_child(farmer)

	tractor = LayeredVehicleScript.new()
	tractor.configure_model(current_vehicle_data)
	tractor.name = "Ursus_C330"
	tractor.z_index = 10
	add_child(tractor)

	foreground_scenery = ForegroundSceneryScript.new()
	foreground_scenery.name = "ForegroundScenery"
	foreground_scenery.z_index = 18
	foreground_scenery.configure(terrain, scenery)
	add_child(foreground_scenery)
	background_tree_wind = TreeWindScript.new()
	background_tree_wind.name = "BackgroundTreeWind"
	background_tree_wind.z_index = -9
	background_tree_wind.configure(self, terrain, scenery, false)
	add_child(background_tree_wind)
	foreground_tree_wind = TreeWindScript.new()
	foreground_tree_wind.name = "ForegroundTreeWind"
	foreground_tree_wind.z_index = 19
	foreground_tree_wind.configure(self, terrain, scenery, true)
	add_child(foreground_tree_wind)

	camera = Camera2D.new()
	camera.name = "Camera2D"
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.5
	camera.zoom = Vector2.ONE * CAMERA_ZOOM_SCALE
	camera.limit_left = -500
	camera.limit_right = RouteTerrainScript.WORLD_WIDTH + 500
	camera.limit_top = -220
	camera.limit_bottom = 900
	add_child(camera)

	var sky_layer := CanvasLayer.new()
	sky_layer.name = "Sky"
	sky_layer.layer = -10
	add_child(sky_layer)
	sky = GameSkyScript.new()
	sky.name = "GameSky"
	sky_layer.add_child(sky)
	sky.configure(terrain.world_seed)
	var weather_layer := CanvasLayer.new()
	weather_layer.name = "Weather"
	weather_layer.layer = -9
	add_child(weather_layer)
	weather = WeatherScript.new()
	weather.name = "Clouds"
	weather_layer.add_child(weather)
	weather.set_mobile_mode(mobile_web_mode)
	weather.configure(terrain.world_seed, saved_weather_type)
	if saved_weather_type >= 0:
		weather.weather = saved_weather_type
		weather._create_clouds()
	var shadow_layer := CanvasLayer.new()
	shadow_layer.name = "CloudShadow"
	shadow_layer.layer = 1
	add_child(shadow_layer)
	weather_shadow = ColorRect.new()
	weather_shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	weather_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shadow_layer.add_child(weather_shadow)

	tractor_smoke = TractorSmokeScript.new()
	tractor_smoke.name = "TractorSmoke"
	# Dym wychodzi zza traktora, a nie zasłania jego karoserii.
	tractor_smoke.z_index = 9
	add_child(tractor_smoke)

	audio_manager = AudioManagerScript.new()
	audio_manager.name = "AudioManager"
	add_child(audio_manager)
	audio_manager.configure_vehicle(current_vehicle_data)

	_build_hud()
	shop_ui = ShopUiScript.new()
	shop_ui.name = "Shop"
	shop_ui.configure(self)
	get_node("HUD").add_child(shop_ui)
	delivery_hud = DeliveryHudScript.new()
	delivery_hud.name = "DeliveryHud"
	delivery_hud.position = Vector2(0.0, HUD_PANEL_SIZE.y)
	delivery_hud.size = Vector2(HUD_PANEL_SIZE.x, 36.0)
	get_node("HUD").add_child(delivery_hud)
	dashboard = DashboardScript.new()
	dashboard.name = "Dashboard"
	dashboard.position = Vector2(235.0, 530.0)
	dashboard.size = Vector2(350.0, 190.0)
	dashboard.set_vehicle(current_vehicle_name)
	dashboard.oil_temperature = saved_oil_temperature
	dashboard.visible = false
	get_node("HUD").add_child(dashboard)
	touch_controls = TouchControlsScript.new()
	touch_controls.name = "TouchControls"
	touch_controls.configure(self)
	get_node("HUD").add_child(touch_controls)
	stripclub = StripclubInteriorScript.new()
	stripclub.name = "StripclubInterior"
	stripclub.configure(self)
	get_node("HUD").add_child(stripclub)
	main_menu = MainMenuScript.new()
	main_menu.name = "MainMenu"
	main_menu.configure(self)
	get_node("HUD").add_child(main_menu)
	dialogue_audio = AudioStreamPlayer.new()
	dialogue_audio.name = "DialogueAudio"
	add_child(dialogue_audio)
	_place_world_immediately()


func _input(event: InputEvent) -> void:
	if audio_manager == null:
		return
	var user_gesture: bool = false
	if event is InputEventScreenTouch:
		user_gesture = event.pressed
	elif event is InputEventMouseButton:
		user_gesture = event.pressed
	elif event is InputEventKey:
		user_gesture = event.pressed
	if user_gesture:
		# Na Web musi wykonać się w tej samej obsłudze gestu użytkownika.
		audio_manager.activate_audio()


func _detect_mobile_runtime() -> bool:
	if OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"):
		return true
	if not OS.has_feature("web"):
		return false
	return bool(JavaScriptBridge.eval(
		"""
		(function () {
			var mobileAgent = /Android|iPhone|iPad|iPod|IEMobile|Opera Mini/i.test(
				navigator.userAgent || ""
			);
			var compactTouchScreen = (navigator.maxTouchPoints || 0) > 1
				&& Math.min(screen.width || 9999, screen.height || 9999) < 900;
			return mobileAgent || compactTouchScreen;
		})();
		""",
		true
	))


func _physics_process(delta: float) -> void:
	if main_menu != null and main_menu.visible:
		tractor_speed = 0.0
		dashboard.visible = false
		_update_visuals(delta)
		_update_hud()
		return
	if celebration_active:
		dashboard.visible = false
		_update_delivery_celebration(delta)
		_update_visuals(delta)
		_update_camera()
		_update_hud()
		return
	_update_delivery_state(delta)
	_handle_action_keys()
	if stripclub != null and stripclub.is_open:
		tractor_speed = 0.0
		dashboard.visible = false
		stripclub.update_interior(delta)
		audio_manager.update_audio(0.0, 1.0, 0.0, false, false)
		_update_hud()
		return
	if shop_ui.visible:
		tractor_speed = 0.0
		dashboard.visible = false
		_update_visuals(delta)
		_update_hud()
		return
	_update_cargo_action(delta)
	_update_baba_dialogue(delta)
	_update_passenger_comments(delta)
	var walking_input := (
		Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_D)
		or Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_RIGHT)
		or _touch_left or _touch_right
	)
	farmer.update_activity(
		delta, player_in_tractor, walking_input,
		is_baba_dialogue_active() or not cargo_action.is_empty()
	)
	animal_bonus_notice = maxf(0.0, animal_bonus_notice - delta)
	drink_quote_clock = maxf(0.0, drink_quote_clock - delta)
	drink_notice_clock = maxf(0.0, drink_notice_clock - delta)
	if drink_quote_clock <= 0.0 and drink_quote_panel != null:
		drink_quote_panel.visible = false
	if drink_notice_clock <= 0.0 and drink_notice_label != null:
		drink_notice_label.text = ""
	hill_tip_clock = maxf(0.0, hill_tip_clock - delta)
	delivery_start_notice_clock = maxf(0.0, delivery_start_notice_clock - delta)
	delivery_stop_notice_clock = maxf(0.0, delivery_stop_notice_clock - delta)
	no_drive_voice_clock = maxf(0.0, no_drive_voice_clock - delta)
	boundary_notice_clock = maxf(0.0, boundary_notice_clock - delta)
	if player_in_tractor:
		_update_tractor(delta)
	else:
		_update_farmer(delta)
	_update_trailers(delta)
	alcohol.update(delta, absf(tractor_speed) * delta if player_in_tractor else 0.0)
	_update_visuals(delta)
	_update_audio_and_smoke(delta)
	_update_camera()
	_update_hud()
	queue_redraw()


func _handle_action_keys() -> void:
	var escape_down := Input.is_key_pressed(KEY_ESCAPE)
	if escape_down and not escape_was_down:
		if stripclub != null and stripclub.is_open:
			stripclub.close_club()
		elif shop_ui.visible:
			shop_ui.close_shop()
		else:
			main_menu.visible = true
	escape_was_down = escape_down
	var f_down := Input.is_key_pressed(KEY_F)
	if f_down and not f_was_down:
		if stripclub != null and stripclub.is_open:
			stripclub.close_club()
		elif shop_ui.visible:
			shop_ui.close_shop()
		elif _near_stripclub():
			stripclub.open_club()
		elif _is_in_farm_shop_range():
			shop_ui.open_shop(false)
		elif _near_roadside_shop():
			shop_ui.open_shop(true)
	f_was_down = f_down
	if shop_ui.visible:
		return
	if stripclub != null and stripclub.is_open:
		return
	if is_baba_dialogue_active():
		_handle_baba_dialogue_input()
		return
	var e_down := Input.is_key_pressed(KEY_E)
	if e_down and not e_was_down:
		if player_in_tractor:
			_exit_tractor()
		elif absf(farmer_x - tractor_x) <= 105.0:
			_enter_tractor()
	e_was_down = e_down

	var l_down := Input.is_key_pressed(KEY_L)
	if l_down and not l_was_down and player_in_tractor and cargo_action.is_empty():
		if tractor_x >= FARM_SHOP_LEFT_X and tractor_x <= FARM_SHOP_RIGHT_X:
			_start_cargo_action("loading")
		elif absf(tractor_x - SALE_X) <= 90.0:
			_start_cargo_action("unloading")
	l_was_down = l_down

	var o_down := Input.is_key_pressed(KEY_O)
	if o_down and not o_was_down and player_in_tractor and absf(tractor_speed) <= 2.7:
		if _can_attach_detached_trailer():
			_attach_nearest_trailer()
		else:
			_detach_last_trailer()
	o_was_down = o_down

	var k_down := Input.is_key_pressed(KEY_K)
	if k_down and not k_was_down and player_in_tractor and absf(tractor_speed) <= 2.7:
		long_rope_enabled = not long_rope_enabled
	k_was_down = k_down

	var p_down := Input.is_key_pressed(KEY_P)
	if p_down and not p_was_down:
		_drink_alcohol()
	p_was_down = p_down


func _update_tractor(delta: float) -> void:
	if not cargo_action.is_empty():
		tractor_speed = 0.0
		return
	var throttle := 0.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or _touch_right:
		throttle += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or _touch_left:
		throttle -= 1.0
	var handbrake := Input.is_key_pressed(KEY_SPACE) or _touch_jump
	if handbrake:
		throttle = 0.0
		tractor_speed = move_toward(tractor_speed, 0.0, 165.0 * delta)
	if alcohol.drunkness <= 0.01:
		tractor_speed = 0.0
		_handle_no_drunk_drive(throttle != 0.0)
		return
	no_drive_attempt_was_down = false
	if delivery_state == "countdown":
		tractor_speed = 0.0
		return
	if farm_drunkness_residual and throttle != 0.0:
		alcohol.drunkness = 0.0
		alcohol.happiness = 0.0
		farm_drunkness_residual = false
		tractor_speed = 0.0
		return

	var direction := signf(throttle)
	var combination_grade := _combination_climb_grade(int(direction)) if direction != 0.0 else 0.0
	var loaded_tons := _loaded_cargo_tons()
	var cargo_multiplier := _cargo_weight_multiplier()
	var power_ratio := _effective_horsepower() / BASE_HORSEPOWER
	var target_kmh := 0.0
	if throttle > 0.0:
		target_kmh = _effective_max_speed_kmh()
		if combination_grade > 0.001:
			target_kmh = _calculate_climb_target_kmh(combination_grade, loaded_tons)
	elif throttle < 0.0:
		target_kmh = -_effective_max_speed_kmh() * 0.40

	var rated_tons := BASE_MAX_PULL_TONS * power_ratio
	var overloaded_steep := (
		throttle > 0.0
		and combination_grade >= STEEP_CLIMB_GRADE
		and loaded_tons > rated_tons + 0.01
	)
	if overloaded_steep:
		overloaded_climb_clock += delta
		wheel_slip_clock = maxf(wheel_slip_clock, 0.18)
		if breakthrough_clock > 0.0:
			breakthrough_clock = maxf(0.0, breakthrough_clock - delta)
			target_kmh = 1.0
		elif rollback_clock > 0.0:
			rollback_clock = maxf(0.0, rollback_clock - delta)
			target_kmh = -1.2
		else:
			target_kmh = 0.25
			if overloaded_climb_clock >= 10.0:
				overloaded_climb_clock = 0.0
				var traction_chance := minf(0.35, 0.22 * rated_tons / maxf(rated_tons, loaded_tons))
				if physics_rng.randf() < traction_chance:
					breakthrough_clock = 22.0
				else:
					var rollback_times: Array[float] = [3.0, 5.0, 7.0, 9.0, 12.0]
					rollback_clock = rollback_times[physics_rng.randi_range(0, rollback_times.size() - 1)]
	else:
		overloaded_climb_clock = 0.0
		rollback_clock = 0.0
		breakthrough_clock = 0.0

	if throttle != 0.0 or rollback_clock > 0.0:
		var target_speed := target_kmh * KMH_TO_PIXELS
		var vehicle_max_px := _effective_max_speed_kmh() * KMH_TO_PIXELS
		var acceleration := _drive_acceleration_px(
			vehicle_max_px, power_ratio, cargo_multiplier
		)
		var deceleration := 48.0 + minf(1.0, combination_grade / MAX_REFERENCE_CLIMB_GRADE) * 36.0
		var response := acceleration if absf(target_speed) > absf(tractor_speed) else deceleration
		tractor_speed = move_toward(tractor_speed, target_speed, response * delta)
	else:
		tractor_speed = move_toward(tractor_speed, 0.0, 38.0 * delta)
		var local_slope: float = terrain.slope_at(tractor_x)
		tractor_speed += sin(local_slope) * 18.0 * delta

	var maximum_px := _effective_max_speed_kmh() * KMH_TO_PIXELS
	if route_actors != null:
		maximum_px = minf(maximum_px, route_actors.tractor_speed_limit_kmh() * KMH_TO_PIXELS)
	tractor_speed = clampf(tractor_speed, -maximum_px * 0.42, maximum_px)
	_update_wheel_slip(delta, combination_grade, throttle > 0.0)
	if alcohol.boost_ramp > 0.0 and not _is_road_vehicle():
		var boost_ramp_progress: float = 1.0 - alcohol.boost_ramp / 2.0
		wheelie_angle = maxf(wheelie_angle, deg_to_rad(8.45) * sin(PI * boost_ramp_progress))

	var previous_x := tractor_x
	var rear_limit := FARM_SHOP_LEFT_X + 78.0
	for chain_index in range(_attached_trailer_count()):
		rear_limit += _current_coupling_distance(chain_index)
	var front_half := maxf(72.0, float(current_vehicle_data.get("full_width", 289.0)) * 0.30)
	var forward_limit := RouteTerrainScript.WORLD_WIDTH - front_half
	tractor_x = clampf(
		tractor_x + tractor_speed * delta,
		rear_limit if _attached_trailer_count() > 0 else FARM_SHOP_LEFT_X,
		forward_limit
	)
	var travelled := tractor_x - previous_x
	if delivery_state == "armed" and absf(tractor_x - delivery_armed_x) >= 1.0:
		delivery_state = "countdown"
		delivery_countdown = 3.65
		tractor_speed = 0.0
		_play_countdown_voice()
	if throttle > 0.0 and tractor_x >= forward_limit - 0.1:
		boundary_notice_text = _tr(
			"Kurwa, a rozładunek? Cofnij się rozładować!!",
			"Fuck, what about unloading? Reverse and unload!!"
		)
		boundary_notice_clock = 4.0
	elif throttle < 0.0 and absf(tractor_x - rear_limit) <= 1.1:
		boundary_notice_text = _tr(
			"Kurwa, a rozładunek? Jedź do przodu rozładować!!",
			"Fuck, what about unloading? Drive forward and unload!!"
		)
		boundary_notice_clock = 4.0
	tractor.add_travelled_distance(travelled)
	farmer_x = tractor_x
	farmer_y = terrain.height_at(tractor_x)
	var current_kmh := absf(tractor_speed) / KMH_TO_PIXELS
	if not hill_tip_shown and combination_grade >= STEEP_CLIMB_GRADE and current_kmh < 5.0:
		hill_tip_shown = true
		hill_tip_clock = 6.0


func _update_farmer(delta: float) -> void:
	if is_baba_dialogue_active():
		farmer.set_state(DrunkFarmerScript.FarmerState.IDLE)
		return
	var requested_direction := 0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or _touch_right:
		requested_direction += 1
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or _touch_left:
		requested_direction -= 1
	var crouching := Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or _touch_crouch
	var jumping := Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_UP) or _touch_jump
	var direction := 0
	if not farmer.is_busy() and not crouching:
		direction = _drunk_walk_direction(delta, requested_direction)

	if jumping and farmer.grounded:
		farmer_vy = -FARMER_JUMP_SPEED
		farmer.grounded = false

	var walk_multiplier: float = alcohol.walking_speed_multiplier()
	var step_speed: float = 26.0 if requested_direction == 0 else (50.0 if drunk_walking_backward else FARMER_SPEED)
	farmer_x = clampf(farmer_x + direction * step_speed * walk_multiplier * delta, 18.0, RouteTerrainScript.WORLD_WIDTH - 18.0)
	var ground_y: float = terrain.height_at(farmer_x) - 2.0
	if not farmer.grounded:
		farmer_vy += FARMER_GRAVITY * delta
		farmer_y += farmer_vy * delta
		if farmer_y >= ground_y:
			farmer_y = ground_y
			farmer_vy = 0.0
			farmer.grounded = true
	else:
		farmer_y = ground_y

	if direction != 0.0:
		farmer.set_facing(direction > 0.0)
	if not farmer.grounded:
		farmer.set_state(DrunkFarmerScript.FarmerState.JUMP)
	elif crouching or farmer_stumble_clock > 0.0:
		farmer.set_state(DrunkFarmerScript.FarmerState.CROUCH)
	elif direction != 0.0:
		farmer.set_state(DrunkFarmerScript.FarmerState.WALK)
	else:
		farmer.set_state(DrunkFarmerScript.FarmerState.IDLE)


func _drunk_walk_direction(delta: float, requested_direction: int) -> int:
	if alcohol.stable_walking and requested_direction != 0:
		farmer_stumble_clock = 0.0
		drunk_walking_backward = false
		return requested_direction
	if farmer_stumble_clock > 0.0:
		farmer_stumble_clock = maxf(0.0, farmer_stumble_clock - delta)
		return 0
	if requested_direction == 0:
		drunk_walk_input = 0
		drunk_steps_remaining = 0
		drunk_walking_backward = false
		idle_step_clock = maxf(0.0, idle_step_clock - delta)
		if idle_step_clock > 0.0:
			return idle_step_direction
		idle_step_delay -= delta
		if idle_step_delay <= 0.0:
			idle_step_direction = 1 if physics_rng.randf() < 0.5 else -1
			idle_step_clock = physics_rng.randf_range(0.20, 0.38)
			idle_step_delay = physics_rng.randf_range(1.4, 4.8)
			return idle_step_direction
		return 0
	idle_step_clock = 0.0
	idle_step_delay = physics_rng.randf_range(1.4, 4.8)
	if requested_direction != drunk_walk_input or drunk_steps_remaining <= 0:
		drunk_walk_input = requested_direction
		drunk_walking_backward = false
		drunk_steps_remaining = physics_rng.randi_range(2, 6)
		drunk_step_clock = 0.0
	drunk_step_clock += delta
	while drunk_step_clock >= 0.25:
		drunk_step_clock -= 0.25
		drunk_steps_remaining -= 1
		if drunk_steps_remaining > 0:
			continue
		if not drunk_walking_backward:
			if alcohol.happiness > 75.0:
				if physics_rng.randf() < 0.10:
					farmer_stumble_clock = physics_rng.randf_range(0.30, 0.58)
				else:
					drunk_steps_remaining = physics_rng.randi_range(2, 6)
			elif alcohol.happiness > 50.0:
				if physics_rng.randf() < 0.32:
					drunk_walking_backward = true
					drunk_steps_remaining = 1
				else:
					drunk_steps_remaining = physics_rng.randi_range(2, 6)
			else:
				drunk_walking_backward = true
				drunk_steps_remaining = physics_rng.randi_range(1, 2)
		elif physics_rng.randf() < 0.34:
			farmer_stumble_clock = physics_rng.randf_range(0.42, 0.84)
			drunk_walking_backward = false
		else:
			drunk_walking_backward = false
			drunk_steps_remaining = physics_rng.randi_range(2, 6)
	return 0 if farmer_stumble_clock > 0.0 else requested_direction * (-1 if drunk_walking_backward else 1)


func _update_trailers(delta: float) -> void:
	var towing_x := tractor_x
	var chain_index := 0
	for index in range(trailers.size()):
		if not trailer_attached[index]:
			continue
		var target_x := towing_x - _current_coupling_distance(chain_index)
		var previous_x := trailer_xs[index]
		var correction_speed := maxf(150.0, absf(tractor_speed) * 2.2)
		trailer_xs[index] = move_toward(trailer_xs[index], target_x, correction_speed * delta)
		trailers[index].add_travelled_distance(trailer_xs[index] - previous_x)
		towing_x = trailer_xs[index]
		chain_index += 1


func _update_visuals(delta: float) -> void:
	var frame_scale := delta * 60.0
	var tractor_pose := _ground_pose(tractor_x, tractor)
	var tractor_target_y: float = tractor_pose.x
	var tractor_target_angle: float = tractor_pose.y
	if not vehicle_pose_initialized or delta <= 0.0:
		tractor_visual_y = tractor_target_y
		tractor_visual_vy = 0.0
		tractor_visual_angle = tractor_target_angle
		tractor_visual_ang_vel = 0.0
		vehicle_pose_initialized = true
	else:
		tractor_visual_vy += (tractor_target_y - tractor_visual_y) * 0.062 * frame_scale
		tractor_visual_vy *= pow(0.84, frame_scale)
		tractor_visual_vy = clampf(tractor_visual_vy, -4.0, 4.0)
		tractor_visual_y += tractor_visual_vy * frame_scale
		var tractor_angle_delta := wrapf(
			tractor_target_angle - tractor_visual_angle, -PI, PI
		)
		tractor_visual_ang_vel += tractor_angle_delta * 0.065 * frame_scale
		tractor_visual_ang_vel *= pow(0.85, frame_scale)
		tractor_visual_ang_vel = clampf(tractor_visual_ang_vel, -0.065, 0.065)
		tractor_visual_angle += tractor_visual_ang_vel * frame_scale
	var tractor_position := Vector2(tractor_x, tractor_visual_y)
	var displayed_vehicle_angle := tractor_visual_angle - wheelie_angle
	tractor.set_body_pose(tractor_position, displayed_vehicle_angle)
	_update_integrated_vehicle_trailer_pose(tractor_position, displayed_vehicle_angle)

	for index in range(trailers.size()):
		var unit_x := trailer_xs[index]
		var trailer_pose := _ground_pose(unit_x, trailers[index])
		var trailer_target_y: float = trailer_pose.x
		var trailer_target_angle: float = trailer_pose.y
		if delta <= 0.0:
			trailer_visual_ys[index] = trailer_target_y
			trailer_visual_vys[index] = 0.0
			trailer_visual_angles[index] = trailer_target_angle
			trailer_visual_ang_vels[index] = 0.0
		else:
			trailer_visual_vys[index] += (
				trailer_target_y - trailer_visual_ys[index]
			) * 0.052 * frame_scale
			trailer_visual_vys[index] *= pow(0.87, frame_scale)
			trailer_visual_vys[index] = clampf(trailer_visual_vys[index], -4.0, 4.0)
			trailer_visual_ys[index] += trailer_visual_vys[index] * frame_scale
			var angle_delta := wrapf(
				trailer_target_angle - trailer_visual_angles[index], -PI, PI
			)
			trailer_visual_ang_vels[index] += angle_delta * 0.050 * frame_scale
			trailer_visual_ang_vels[index] *= pow(0.88, frame_scale)
			trailer_visual_ang_vels[index] = clampf(
				trailer_visual_ang_vels[index], -0.065, 0.065
			)
			trailer_visual_angles[index] += trailer_visual_ang_vels[index] * frame_scale
		trailers[index].position = Vector2(unit_x, trailer_visual_ys[index])
		trailers[index].rotation = trailer_visual_angles[index]

	if player_in_tractor:
		farmer.z_index = 8
		farmer.ensure_seated_visual()
		var occupant_scale := float(current_vehicle_data.get("occupant_scale", 1.0))
		farmer.scale = Vector2.ONE * occupant_scale
		var seat_offset := Vector2(
			float(current_vehicle_data.get("seat_x", -26.8)),
			float(current_vehicle_data.get("seat_y", -16.0))
		).rotated(displayed_vehicle_angle)
		farmer.position = tractor_position + seat_offset
		farmer.rotation = displayed_vehicle_angle
		farmer.set_facing(tractor_speed >= -0.1)
	else:
		farmer.z_index = 15
		farmer.ensure_on_foot_visual()
		farmer.position = Vector2(farmer_x, farmer_y)
		farmer.rotation = 0.0
	farmer.update_animation(delta)


func _update_integrated_vehicle_trailer_pose(
	vehicle_position: Vector2, vehicle_angle: float
) -> void:
	if tractor == null or not tractor.has_integrated_trailer():
		return
	var hitch_world: Vector2 = (
		vehicle_position + tractor.integrated_trailer_hitch_offset().rotated(vehicle_angle)
	)
	var axle_vector: Vector2 = tractor.integrated_trailer_axle_vector()
	if axle_vector.length_squared() <= 0.001:
		return
	# Najpierw szacujemy X osi przyczepki z bieżącego ustawienia auta, potem
	# kierujemy koło na rzeczywistą wysokość drogi. Zaczep zostaje nieruchomy,
	# a przyczepka może przełamać się względem nadwozia na szczycie górki.
	var estimated_axle: Vector2 = hitch_world + axle_vector.rotated(vehicle_angle)
	var wheel_radius: float = tractor.integrated_trailer_wheel_radius()
	var trailer_sink := float(current_vehicle_data.get("trailer_ground_sink", 0.0))
	var desired_axle := Vector2(
		estimated_axle.x,
		terrain.height_at(estimated_axle.x) - wheel_radius + trailer_sink
	)
	var hitch_to_ground: Vector2 = desired_axle - hitch_world
	if hitch_to_ground.length_squared() <= 0.001:
		return
	var trailer_world_angle: float = hitch_to_ground.angle() - axle_vector.angle()
	tractor.set_integrated_trailer_world_angle(trailer_world_angle, vehicle_angle)


func _update_audio_and_smoke(delta: float) -> void:
	var speed_kmh := absf(tractor_speed) / KMH_TO_PIXELS
	var grade := _combination_climb_grade(1)
	var hill_load := clampf(grade / MAX_REFERENCE_CLIMB_GRADE, 0.0, 1.0)
	audio_manager.update_audio(
		speed_kmh, _effective_max_speed_kmh(), hill_load,
		wheel_slip_clock > 0.0, player_in_tractor
	)
	var throttle_open := (
		Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_D)
		or Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_RIGHT)
		or _touch_left or _touch_right
	)
	dashboard.set_vehicle(current_vehicle_name)
	dashboard.visible = (
		player_in_tractor
		and dashboard.definitions.has(current_vehicle_name)
		and main_menu != null and not main_menu.visible
		and shop_ui != null and not shop_ui.visible
		and (stripclub == null or not stripclub.is_open)
		and not celebration_active
	)
	if player_in_tractor:
		dashboard.update_state(
			delta, speed_kmh / maxf(1.0, _effective_max_speed_kmh()),
			throttle_open, hill_load, wheel_slip_clock > 0.0
		)
	var has_stack := current_vehicle_name != "Fiat 126p" and current_vehicle_name != "Autosan H9-21"
	var exhaust_offset: Vector2 = tractor.exhaust_offset().rotated(tractor.rotation)
	tractor_smoke.update_smoke(
		delta, tractor.position + exhaust_offset, tractor_speed >= 0.0,
		speed_kmh, hill_load, has_stack and player_in_tractor
	)
	if weather_shadow != null:
		var shadow_alpha: float = minf(0.30, weather.shadow_strength() * 0.30)
		weather_shadow.color = Color(0.16, 0.25, 0.26, shadow_alpha)


func _ground_angle(world_x: float, half_span: float) -> float:
	var left_y: float = terrain.height_at(world_x - half_span)
	var right_y: float = terrain.height_at(world_x + half_span)
	return atan2(right_y - left_y, half_span * 2.0)


func _ground_pose(world_x: float, visual: Node) -> Vector2:
	var back_offset: float = visual.back_axle_offset()
	var front_offset: float = visual.front_axle_offset()
	if front_offset < back_offset:
		var swap := front_offset
		front_offset = back_offset
		back_offset = swap
	var back_y: float = terrain.height_at(world_x + back_offset)
	var front_y: float = terrain.height_at(world_x + front_offset)
	var angle := atan2(front_y - back_y, maxf(1.0, front_offset - back_offset))
	var center_y := (
		(back_y + front_y) * 0.5
		- float(visual.ground_clearance())
		+ float(visual.ground_sink())
	)
	return Vector2(center_y, angle)


func _update_camera() -> void:
	var target: Vector2 = tractor.position if player_in_tractor else farmer.position + Vector2(0.0, -35.0)
	var visible_half_width := get_viewport_rect().size.x * 0.5 / camera.zoom.x
	camera.position = Vector2(
		clampf(
			target.x, FARM_CAMERA_CENTER_X,
			RouteTerrainScript.WORLD_WIDTH - visible_half_width
		),
		target.y - 30.0
	)


func _exit_tractor() -> void:
	player_in_tractor = false
	farmer.force_on_foot_pose(DrunkFarmerScript.FarmerState.IDLE)
	tractor_speed = move_toward(tractor_speed, 0.0, 45.0)
	var right_side := tractor_x + 95.0
	farmer_x = right_side if right_side < RouteTerrainScript.WORLD_WIDTH - 24.0 else tractor_x - 95.0
	farmer_y = terrain.height_at(farmer_x) - 2.0
	farmer.grounded = true
	farmer_vy = 0.0
	farmer.set_facing(farmer_x >= tractor_x)


func _enter_tractor() -> void:
	player_in_tractor = true
	farmer.force_seated_pose()
	farmer_x = tractor_x
	farmer_y = terrain.height_at(tractor_x)
	farmer_vy = 0.0
	farmer.grounded = true


func _place_world_immediately() -> void:
	farmer_y = terrain.height_at(farmer_x)
	vehicle_pose_initialized = false
	for index in range(trailers.size()):
		var trailer_pose := _ground_pose(trailer_xs[index], trailers[index])
		trailer_visual_ys[index] = trailer_pose.x
		trailer_visual_vys[index] = 0.0
		trailer_visual_angles[index] = trailer_pose.y
		trailer_visual_ang_vels[index] = 0.0
		trailers[index].position = Vector2(trailer_xs[index], trailer_visual_ys[index])
	var tractor_pose := _ground_pose(tractor_x, tractor)
	tractor_visual_y = tractor_pose.x
	tractor_visual_vy = 0.0
	tractor_visual_angle = tractor_pose.y
	tractor_visual_ang_vel = 0.0
	tractor.position = Vector2(tractor_x, tractor_visual_y)
	camera.position = Vector2(FARM_CAMERA_CENTER_X, terrain.height_at(tractor_x) - 65.0)
	_update_visuals(0.0)
	_update_hud()


func _make_info_label(
	layer: CanvasLayer, position: Vector2, label_size: Vector2 = Vector2(170.0, 22.0)
) -> Label:
	var label := Label.new()
	label.position = position
	label.size = label_size
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color.WHITE)
	layer.add_child(label)
	return label


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	layer.layer = 10
	add_child(layer)

	var info_back := ColorRect.new()
	info_back.name = "InfoPanel"
	info_back.position = Vector2.ZERO
	# Jeden niski panel: informacje gry po lewej, poziome potrzeby i cały
	# inwentarz alkoholu po prawej.
	info_back.size = HUD_PANEL_SIZE
	info_back.color = Color(CHAT_BACKGROUND, 0.88)
	layer.add_child(info_back)

	money_label = _make_info_label(layer, Vector2(10.0, 5.0), Vector2(165.0, 22.0))

	velocity_label = Label.new()
	velocity_label.position = Vector2(10.0, 29.0)
	velocity_label.size = Vector2(168.0, 22.0)
	velocity_label.add_theme_font_size_override("font_size", 14)
	layer.add_child(velocity_label)

	state_label = Label.new()
	state_label.visible = false
	layer.add_child(state_label)

	seed_label = Label.new()
	seed_label.position = Vector2(178.0, 5.0)
	seed_label.size = Vector2(138.0, 22.0)
	seed_label.add_theme_font_size_override("font_size", 14)
	seed_label.add_theme_color_override("font_color", Color("#b9d59c"))
	layer.add_child(seed_label)

	cargo_label = Label.new()
	cargo_label.position = Vector2(318.0, 5.0)
	cargo_label.size = Vector2(234.0, 22.0)
	cargo_label.add_theme_font_size_override("font_size", 14)
	cargo_label.add_theme_color_override("font_color", Color("#e4c86e"))
	layer.add_child(cargo_label)
	power_label = _make_info_label(layer, Vector2(296.0, 29.0), Vector2(258.0, 22.0))
	fps_label = _make_info_label(layer, Vector2(178.0, 29.0), Vector2(116.0, 22.0))
	fps_label.add_theme_color_override("font_color", Color("#aeff68"))

	action_label = Label.new()
	action_label.position = Vector2(650.0, 106.0)
	action_label.size = Vector2(370.0, 62.0)
	action_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	action_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	action_label.add_theme_font_size_override("font_size", 22)
	action_label.add_theme_color_override("font_color", Color("#f0d477"))
	layer.add_child(action_label)

	needs_hud = NeedsHudScript.new()
	needs_hud.name = "NeedsHud"
	needs_hud.position = Vector2(570.0, 3.0)
	needs_hud.size = Vector2(378.0, 60.0)
	layer.add_child(needs_hud)

	drink_notice_label = Label.new()
	drink_notice_label.position = Vector2(345.0, 520.0)
	drink_notice_label.size = Vector2(590.0, 34.0)
	drink_notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	drink_notice_label.add_theme_font_size_override("font_size", 18)
	drink_notice_label.add_theme_color_override("font_color", Color("#d88be4"))
	layer.add_child(drink_notice_label)

	drink_quote_panel = ColorRect.new()
	drink_quote_panel.position = Vector2(380.0, 310.0)
	drink_quote_panel.size = Vector2(520.0, 118.0)
	drink_quote_panel.color = CHAT_BACKGROUND
	drink_quote_panel.visible = false
	layer.add_child(drink_quote_panel)

	drink_quote_label = Label.new()
	drink_quote_label.position = Vector2(15.0, 10.0)
	drink_quote_label.size = Vector2(490.0, 98.0)
	drink_quote_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	drink_quote_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	drink_quote_label.add_theme_font_size_override("font_size", 16)
	drink_quote_label.add_theme_color_override("font_color", CHAT_TEXT)
	drink_quote_panel.add_child(drink_quote_label)

	delivery_result_panel = ColorRect.new()
	delivery_result_panel.position = Vector2(310.0, 105.0)
	delivery_result_panel.size = Vector2(660.0, 150.0)
	delivery_result_panel.color = Color(0.025, 0.04, 0.025, 0.96)
	delivery_result_panel.visible = false
	layer.add_child(delivery_result_panel)
	delivery_result_label = Label.new()
	delivery_result_label.position = Vector2(20.0, 10.0)
	delivery_result_label.size = Vector2(620.0, 132.0)
	delivery_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	delivery_result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	delivery_result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	delivery_result_label.add_theme_font_size_override("font_size", 19)
	delivery_result_label.add_theme_color_override("font_color", Color("#e6eec1"))
	delivery_result_panel.add_child(delivery_result_label)
	sale_bubble_panel = ColorRect.new()
	sale_bubble_panel.position = Vector2(400.0, 35.0)
	sale_bubble_panel.size = Vector2(480.0, 58.0)
	sale_bubble_panel.color = CHAT_BACKGROUND
	sale_bubble_panel.visible = false
	layer.add_child(sale_bubble_panel)
	sale_bubble_label = Label.new()
	sale_bubble_label.position = Vector2(12.0, 7.0)
	sale_bubble_label.size = Vector2(456.0, 44.0)
	sale_bubble_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sale_bubble_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sale_bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sale_bubble_label.add_theme_font_size_override("font_size", 16)
	sale_bubble_label.add_theme_color_override("font_color", CHAT_TEXT)
	sale_bubble_panel.add_child(sale_bubble_label)

	baba_dialogue_panel = ColorRect.new()
	baba_dialogue_panel.position = Vector2(245.0, 450.0)
	baba_dialogue_panel.size = Vector2(790.0, 162.0)
	baba_dialogue_panel.color = CHAT_BACKGROUND
	baba_dialogue_panel.visible = false
	layer.add_child(baba_dialogue_panel)

	baba_dialogue_speaker = Label.new()
	baba_dialogue_speaker.position = Vector2(18.0, 10.0)
	baba_dialogue_speaker.size = Vector2(750.0, 24.0)
	baba_dialogue_speaker.add_theme_font_size_override("font_size", 17)
	baba_dialogue_speaker.add_theme_color_override("font_color", Color("#f0d477"))
	baba_dialogue_panel.add_child(baba_dialogue_speaker)

	baba_dialogue_text = Label.new()
	baba_dialogue_text.position = Vector2(18.0, 38.0)
	baba_dialogue_text.size = Vector2(750.0, 104.0)
	baba_dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	baba_dialogue_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	baba_dialogue_text.add_theme_font_size_override("font_size", 18)
	baba_dialogue_text.add_theme_color_override("font_color", CHAT_TEXT)
	baba_dialogue_panel.add_child(baba_dialogue_text)

	baba_choice_panel = VBoxContainer.new()
	baba_choice_background = ColorRect.new()
	baba_choice_background.position = Vector2(297.0, 352.0)
	baba_choice_background.size = Vector2(686.0, 172.0)
	baba_choice_background.color = CHAT_BACKGROUND
	baba_choice_background.visible = false
	layer.add_child(baba_choice_background)
	baba_choice_panel.position = Vector2(305.0, 360.0)
	baba_choice_panel.size = Vector2(670.0, 156.0)
	baba_choice_panel.visible = false
	layer.add_child(baba_choice_panel)
	var baba_choices := [
		"1. Podwieź babę darmo",
		"2. Podwieź babę za wino",
		"3. Olej babę, jedź za nią"
	]
	for index in range(baba_choices.size()):
		var choice := Button.new()
		choice.text = baba_choices[index]
		choice.custom_minimum_size = Vector2(670.0, 46.0)
		choice.add_theme_font_size_override("font_size", 20)
		choice.add_theme_color_override("font_color", Color.WHITE)
		choice.add_theme_color_override("font_hover_color", Color("#f0d477"))
		choice.add_theme_color_override("font_pressed_color", Color("#f0d477"))
		choice.focus_mode = Control.FOCUS_NONE
		choice.mouse_filter = Control.MOUSE_FILTER_STOP
		choice.pressed.connect(_choose_baba_option.bind(index + 1))
		baba_choice_panel.add_child(choice)

	passenger_bubble = ColorRect.new()
	passenger_bubble.position = Vector2(650.0, 238.0)
	passenger_bubble.size = Vector2(470.0, 92.0)
	passenger_bubble.color = CHAT_BACKGROUND
	passenger_bubble.visible = false
	layer.add_child(passenger_bubble)
	passenger_bubble_label = Label.new()
	passenger_bubble_label.position = Vector2(12.0, 8.0)
	passenger_bubble_label.size = Vector2(446.0, 76.0)
	passenger_bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	passenger_bubble_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	passenger_bubble_label.add_theme_color_override("font_color", CHAT_TEXT)
	passenger_bubble_label.add_theme_font_size_override("font_size", 15)
	passenger_bubble.add_child(passenger_bubble_label)


func _update_hud() -> void:
	if velocity_label == null:
		return
	var speed_kmh := absf(tractor_speed) / KMH_TO_PIXELS
	money_label.text = "%s: $%.2f" % [_tr("Pieniądze", "Money"), money_cents / 100.0]
	velocity_label.text = ("%s: %4.1f km/h" % [_tr("Prędkość", "Speed"), speed_kmh])
	state_label.text = ""
	seed_label.text = "%s: %d/%d" % [
		_tr("Przyczepy", "Trailers"), _attached_trailer_count(), trailers.size()
	]
	cargo_label.text = "%s: %.0f%% | %.1f t" % [
		_tr("Ładunek", "Cargo"), _cargo_fraction() * 100.0, _loaded_cargo_tons()
	]
	power_label.text = "%s: %d %s | max %.1f t" % [
		_tr("Moc", "Power"), int(round(_effective_horsepower())),
		_tr("KM", "HP"), BASE_MAX_PULL_TONS * _effective_horsepower() / BASE_HORSEPOWER
	]
	fps_label.text = "FPS: %.1f" % Engine.get_frames_per_second()
	action_label.text = _cargo_action_text()
	if animal_bonus_notice > 0.0:
		action_label.text = _tr("BONUS ZA ZWIERZĘ: +30 $", "ANIMAL BONUS: +$30")
	elif boundary_notice_clock > 0.0:
		action_label.text = boundary_notice_text
	elif hill_tip_clock > 0.0:
		action_label.text = _tr(
			"Jeśli sobie wypijesz w trakcie jazdy pod stromą górkę, traktor nabierze mocy",
			"Drink while climbing a steep hill to give the tractor a power boost"
		)
	elif delivery_start_notice_clock > 0.0:
		action_label.text = _tr("CZAS START!", "TIMER START!")
	elif delivery_stop_notice_clock > 0.0:
		action_label.text = _tr("CZAS STOP!", "TIMER STOP!")
	elif alcohol.drunkness <= 0.01 and player_in_tractor:
		action_label.text = no_drive_text
	elif _near_stripclub():
		var club_blink := int(Time.get_ticks_msec() / 360) % 2 == 0
		action_label.text = (
			_tr("F — WEJDŹ DO KLUBU", "F — ENTER CLUB") if club_blink else ""
		)
	needs_hud.set_values(
		alcohol.happiness, alcohol.drunkness, alcohol.permille,
		alcohol.inventory, alcohol.selected_type
	)
	needs_hud.language = language
	delivery_hud.language = language
	_update_drink_bubble_position()
	_update_passenger_bubble_position()
	_update_sale_bubble_position()
	delivery_hud.set_values(
		delivery_state, delivery_time, _calculate_delivery_bonus(),
		clampf((tractor_x - 70.0) / (SALE_X - 70.0), 0.0, 1.0),
		delivery_countdown
	)
	delivery_hud.visible = (
		delivery_hud.visible
		and shop_ui != null and not shop_ui.visible
		and (stripclub == null or not stripclub.is_open)
		and main_menu != null and not main_menu.visible
	)


func add_trailer(trailer_name: String = "Trzytonowka_3t") -> bool:
	if trailers.size() >= MAX_ACTIVE_TRAILERS:
		return false
	if is_catalog_item_demo_locked("trailer", trailer_name):
		return false
	var unit := LayeredTrailerScript.new()
	var index := trailers.size()
	unit.configure_model(VehicleCatalogScript.trailer(trailer_name))
	unit.name = "Trailer_%d" % (index + 1)
	# Najdalsza przyczepa jest rysowana pierwsza; najbliższa ciągnika
	# pozostaje na wierzchu przy nałożeniu zestawu na stromej trasie.
	unit.z_index = MAX_ACTIVE_TRAILERS + 4 - index
	add_child(unit)
	trailers.append(unit)
	trailer_attached.append(true)
	trailer_cargo.append(0.0)
	trailer_names.append(trailer_name)
	var initial_x := tractor_x
	for chain_index in range(index + 1):
		initial_x -= _current_coupling_distance(chain_index)
	trailer_xs.append(initial_x)
	var initial_pose := _ground_pose(initial_x, unit)
	trailer_visual_ys.append(initial_pose.x)
	trailer_visual_vys.append(0.0)
	trailer_visual_angles.append(initial_pose.y)
	trailer_visual_ang_vels.append(0.0)
	return true


func _attached_trailer_count() -> int:
	var count := 0
	for attached in trailer_attached:
		if attached:
			count += 1
	return count


func _current_coupling_distance(chain_index: int = 0) -> float:
	if not long_rope_enabled or chain_index != 0:
		return TRAILER_DISTANCE
	# Krótki joint ma 8 px, a długi długość korpusu bieżącego pojazdu.
	var body_length: float = float(current_vehicle_data.get("full_width", 289.0)) * 0.60
	return TRAILER_DISTANCE + maxf(32.0, body_length - 8.0)


func _loaded_cargo_tons() -> float:
	var total := 0.0
	for index in range(trailer_cargo.size()):
		if trailer_attached[index]:
			var data: Dictionary = VehicleCatalogScript.trailer(trailer_names[index])
			total += trailer_cargo[index] * float(data.capacity)
	return total


func _cargo_weight_multiplier() -> float:
	var loaded_tons := _loaded_cargo_tons()
	if loaded_tons <= 0.01:
		return 1.0
	var power_ratio := _effective_horsepower() / BASE_HORSEPOWER
	return 1.0 + (loaded_tons / 3.0) / power_ratio * 1.25


func _smoothed_slope(world_x: float, radius: float) -> float:
	var left := maxf(0.0, world_x - radius)
	var right := minf(RouteTerrainScript.WORLD_WIDTH - 1.0, world_x + radius)
	return atan2(terrain.height_at(right) - terrain.height_at(left), maxf(1.0, right - left))


func _combination_climb_grade(direction: int) -> float:
	if direction == 0:
		return 0.0
	var tractor_slope := _smoothed_slope(tractor_x, 86.0)
	var tractor_grade := -direction * tan(tractor_slope)
	var weighted_grade := 0.0
	var total_weight := 0.0
	for index in range(trailers.size()):
		if not trailer_attached[index]:
			continue
		var trailer_slope := _smoothed_slope(trailer_xs[index], 58.0)
		var data: Dictionary = VehicleCatalogScript.trailer(trailer_names[index])
		var weight := 1.0 + trailer_cargo[index] * float(data.capacity)
		weighted_grade += tan(trailer_slope) * weight
		total_weight += weight
	if total_weight <= 0.0:
		return maxf(0.0, tractor_grade)
	var trailer_grade := -direction * weighted_grade / total_weight
	return maxf(0.0, tractor_grade * 0.30 + trailer_grade * 0.70)


func _calculate_climb_target_kmh(grade: float, loaded_tons: float) -> float:
	var base_vehicle_horsepower := maxf(
		1.0, float(current_vehicle_data.get("horsepower", BASE_HORSEPOWER))
	)
	var sustained_horsepower := maxf(
		1.0,
		base_vehicle_horsepower + alcohol.trip_horsepower_bonus
	)
	var vehicle_power_ratio := base_vehicle_horsepower / BASE_HORSEPOWER
	var temporary_boost_ratio := maxf(
		1.0, _effective_horsepower() / sustained_horsepower
	)
	var power_ratio := sustained_horsepower / BASE_HORSEPOWER * temporary_boost_ratio
	var rated_tons := BASE_MAX_PULL_TONS * power_ratio
	if loaded_tons > rated_tons + 0.01:
		return 1.0
	var trip_speed_bonus := _trip_speed_bonus_kmh()
	var steep_kmh := (
		5.0 * maxf(0.5, vehicle_power_ratio * temporary_boost_ratio)
		+ trip_speed_bonus
	)
	if loaded_tons > 0.01:
		# Stała moc danego modelu nadal określa jego przewagę prędkości
		# (np. 600 KM jedzie 2x szybciej od bazowych 300 KM). Chwilowy
		# alkoholowy boost redukuje natomiast odczuwalny ciężar zestawu:
		# 9 t przy boost x3 zachowuje się jak 3 t bez boostu.
		var effective_loaded_tons := loaded_tons / temporary_boost_ratio
		var c330_kmh := 0.0
		if effective_loaded_tons <= 3.0:
			c330_kmh = 10.0
		elif effective_loaded_tons <= 6.0:
			c330_kmh = 10.0 - (effective_loaded_tons - 3.0) * (5.0 / 3.0)
		elif effective_loaded_tons <= 9.0:
			c330_kmh = 5.0 - (effective_loaded_tons - 6.0) * (4.0 / 3.0)
		steep_kmh = maxf(
			1.0, c330_kmh * vehicle_power_ratio + trip_speed_bonus
		)
	var grade_ratio := clampf(grade / MAX_REFERENCE_CLIMB_GRADE, 0.0, 1.0)
	var gentler_hill_bonus := 8.0 * (1.0 - grade_ratio)
	return clampf(
		steep_kmh + gentler_hill_bonus,
		0.0, _effective_max_speed_kmh()
	)


func _trip_speed_bonus_kmh() -> float:
	return (
		maxf(0.0, alcohol.trip_horsepower_bonus)
		/ 10.0 * TRIP_SPEED_BONUS_PER_10_HP
	)


func _effective_max_speed_kmh() -> float:
	return float(current_vehicle_data.max_speed) + _trip_speed_bonus_kmh()


func _vehicle_acceleration_multiplier() -> float:
	return maxf(
		0.1, float(current_vehicle_data.get("acceleration_multiplier", 1.0))
	)


func _drive_acceleration_px(
	vehicle_max_px: float, power_ratio: float, cargo_multiplier: float
) -> float:
	return (
		(vehicle_max_px / 5.0) * power_ratio / maxf(0.1, cargo_multiplier)
		* _vehicle_acceleration_multiplier()
	)


func _effective_horsepower() -> float:
	return maxf(
		1.0,
		(float(current_vehicle_data.get("horsepower", BASE_HORSEPOWER))
			+ alcohol.trip_horsepower_bonus) * alcohol.boost_multiplier
	)


func _is_road_vehicle() -> bool:
	return current_vehicle_name in ["Fiat 126p", "Autosan H9-21"]


func switch_vehicle_model(model_name: String) -> bool:
	if not VehicleCatalogScript.TRACTORS.has(model_name):
		return false
	if is_catalog_item_demo_locked("tractor", model_name):
		return false
	var previous_name := current_vehicle_name
	current_vehicle_name = model_name
	current_vehicle_data = VehicleCatalogScript.tractor(model_name)
	tractor.configure_model(current_vehicle_data)
	if audio_manager != null:
		audio_manager.configure_vehicle(current_vehicle_data)
	dashboard.set_vehicle(model_name)
	dashboard.reset_temperature()
	tractor_speed = 0.0
	wheelie_angle = 0.0
	wheel_slip_clock = 0.0
	vehicle_pose_initialized = false
	if model_name == "Fiat 126p" or model_name == "Autosan H9-21":
		road_trailer_attachment_explicit = false
		for index in range(trailer_attached.size()):
			trailer_attached[index] = false
	elif previous_name == "Fiat 126p" or previous_name == "Autosan H9-21":
		for index in range(trailer_attached.size()):
			trailer_attached[index] = true
		road_trailer_attachment_explicit = false
	return true


func award_animal_bonus() -> void:
	money_cents += 3000
	animal_bonus_notice = 2.6


func animal_was_hit(is_calf: bool) -> void:
	if not is_calf:
		return
	if route_actors != null and route_actors.baba_is_riding():
		passenger_urgent_queue = [15, 16, 17]
		passenger_urgent_delay = 0.0


func rebuild_active_trailers() -> void:
	for unit in trailers:
		remove_child(unit)
		unit.queue_free()
	trailers.clear()
	trailer_xs.clear()
	trailer_cargo.clear()
	trailer_attached.clear()
	trailer_names.clear()
	trailer_visual_ys.clear()
	trailer_visual_vys.clear()
	trailer_visual_angles.clear()
	trailer_visual_ang_vels.clear()
	for trailer_name in active_trailer_names:
		add_trailer(trailer_name)
	if current_vehicle_name in ["Fiat 126p", "Autosan H9-21"] and not road_trailer_attachment_explicit:
		for index in range(trailer_attached.size()):
			trailer_attached[index] = false
	trailer = trailers[0] if not trailers.is_empty() else null


func _is_in_farm_shop_range() -> bool:
	var player_x := tractor_x if player_in_tractor else farmer_x
	return player_x >= FARM_SHOP_LEFT_X and player_x <= FARM_SHOP_RIGHT_X


func _near_roadside_shop() -> bool:
	var player_x := tractor_x if player_in_tractor else farmer_x
	for shop_x in scenery.shop_positions:
		if absf(player_x - shop_x) <= 250.0:
			return true
	return false


func _near_stripclub() -> bool:
	if scenery == null or scenery.stripclub_position <= 0.0:
		return false
	var player_x := tractor_x if player_in_tractor else farmer_x
	return absf(player_x - scenery.stripclub_position) <= 220.0


func start_baba_dialogue() -> void:
	if baba_dialogue_state >= 0:
		return
	if not player_in_tractor:
		farmer.force_on_foot_pose(DrunkFarmerScript.FarmerState.IDLE)
	baba_dialogue_state = 0
	baba_dialogue_clock = 5.0
	_show_baba_dialogue_line(
		"BABA", _tr("Chłopie aleś ty najebany, gdzie jedzie?", "Man, you're drunk as hell. Where are you going?"), 1, true
	)


func is_baba_dialogue_active() -> bool:
	return baba_dialogue_state >= 0


func _update_baba_dialogue(delta: float) -> void:
	if baba_dialogue_state < 0 or baba_dialogue_state == 3:
		return
	baba_dialogue_clock -= delta
	if baba_dialogue_clock > 0.0:
		return
	if baba_dialogue_state == 0:
		baba_dialogue_state = 1
		baba_dialogue_clock = 5.0
		_show_baba_dialogue_line(
			"FARMER", _tr("Jadym do zborze kórwa sprzedać, nie widzi?", "I'm going to sell the bloody grain, can't you see?"), 2, false
		)
	elif baba_dialogue_state == 1:
		baba_dialogue_state = 2
		baba_dialogue_clock = 5.0
		_show_baba_dialogue_line(
			"BABA", _tr("Podwieź mnie chłopie, ja na targ leze, to mnie podrodze.", "Give me a ride, man. I'm walking to the market and it's on your way."), 3, true
		)
	elif baba_dialogue_state == 2:
		baba_dialogue_state = 3
		baba_dialogue_panel.visible = false
		baba_choice_panel.visible = true
		baba_choice_background.visible = true
		_position_baba_choice_panel()
		baba_choice_index = 0
		_refresh_baba_choice_colors()
	elif baba_dialogue_state == 4:
		_finish_baba_dialogue(2)


func _show_baba_dialogue_line(speaker: String, text: String, voice_id: int, baba_voice: bool) -> void:
	baba_dialogue_panel.visible = true
	baba_choice_panel.visible = false
	baba_choice_background.visible = false
	baba_dialogue_speaker.text = speaker
	baba_dialogue_text.text = text
	var screen_anchor := _world_to_screen(tractor.position)
	var bubble_width := clampf(float(text.length()) * 8.6 + 56.0, 390.0, 820.0)
	var text_width := bubble_width - 16.0
	var chars_per_line := maxi(1, int(text_width / 9.4))
	var line_count := _wrapped_line_count(text, chars_per_line)
	var bubble_height := 39.0 + line_count * 23.0
	baba_dialogue_panel.position = Vector2(
		clampf(screen_anchor.x - bubble_width * 0.5, 18.0, 1280.0 - bubble_width - 18.0),
		clampf(
			screen_anchor.y - bubble_height - 138.0,
			106.0, 380.0
		)
	)
	baba_dialogue_panel.size = Vector2(bubble_width, bubble_height)
	baba_dialogue_speaker.position = Vector2(8.0, 5.0)
	baba_dialogue_speaker.size = Vector2(bubble_width - 16.0, 21.0)
	baba_dialogue_text.position = Vector2(8.0, 27.0)
	baba_dialogue_text.size = Vector2(bubble_width - 16.0, bubble_height - 32.0)
	var path := "res://assets/audio/dialogue/dialogue_%03d.ogg" % voice_id
	if language == "PL" and ResourceLoader.exists(path):
		dialogue_audio.stream = load(path)
		dialogue_audio.volume_db = BABA_DIALOGUE_VOLUME_DB if baba_voice else FARMER_DIALOGUE_VOLUME_DB
		dialogue_audio.play()


func _handle_baba_dialogue_input() -> void:
	if baba_dialogue_state != 3:
		return
	var up_down := Input.is_key_pressed(KEY_UP)
	var down_down := Input.is_key_pressed(KEY_DOWN)
	var enter_down := Input.is_key_pressed(KEY_ENTER) or Input.is_key_pressed(KEY_KP_ENTER)
	if up_down and not dialogue_up_was_down:
		baba_choice_index = posmod(baba_choice_index - 1, 3)
		_refresh_baba_choice_colors()
	if down_down and not dialogue_down_was_down:
		baba_choice_index = posmod(baba_choice_index + 1, 3)
		_refresh_baba_choice_colors()
	var direct_choice := 0
	if Input.is_key_pressed(KEY_1):
		direct_choice = 1
	elif Input.is_key_pressed(KEY_2):
		direct_choice = 2
	elif Input.is_key_pressed(KEY_3):
		direct_choice = 3
	if direct_choice > 0:
		_choose_baba_option(direct_choice)
	elif enter_down and not dialogue_enter_was_down:
		_choose_baba_option(baba_choice_index + 1)
	dialogue_up_was_down = up_down
	dialogue_down_was_down = down_down
	dialogue_enter_was_down = enter_down


func _refresh_baba_choice_colors() -> void:
	for index in range(baba_choice_panel.get_child_count()):
		var button := baba_choice_panel.get_child(index) as Button
		button.add_theme_color_override(
			"font_color", Color("#f0d477") if index == baba_choice_index else Color.WHITE
		)


func _choose_baba_option(choice: int) -> void:
	baba_choice_panel.visible = false
	if choice == 2:
		alcohol.inventory.wine = int(alcohol.inventory.wine) + 1
		baba_dialogue_state = 4
		baba_dialogue_clock = 3.0
		_show_baba_dialogue_line("FARMER", _tr("No to dawaj to wino... gul, gul... BEK!", "Then give me that wine... glug, glug... BURP!"), 0, false)
	else:
		_finish_baba_dialogue(choice)


func _finish_baba_dialogue(choice: int) -> void:
	baba_dialogue_state = -2
	baba_dialogue_panel.visible = false
	baba_choice_panel.visible = false
	baba_choice_background.visible = false
	route_actors.set_baba_choice(choice)


func _update_passenger_comments(delta: float) -> void:
	if passenger_comment_clock > 0.0:
		passenger_comment_clock = maxf(0.0, passenger_comment_clock - delta)
		if passenger_comment_clock <= 0.0:
			passenger_bubble.visible = false
	if not passenger_urgent_queue.is_empty():
		passenger_urgent_delay = maxf(0.0, passenger_urgent_delay - delta)
		if passenger_urgent_delay <= 0.0 and passenger_comment_clock <= 0.0:
			_show_passenger_comment(passenger_urgent_queue.pop_front())
			passenger_urgent_delay = 0.35
		return
	if route_actors == null or not route_actors.baba_is_riding() or passenger_comment_count >= 5:
		return
	passenger_comment_delay -= delta
	if passenger_comment_delay > 0.0:
		return
	var speed_kmh := absf(tractor_speed) / KMH_TO_PIXELS
	var candidates: Array[int] = []
	if speed_kmh < 10.0:
		candidates = [5,6,7,8]
	elif speed_kmh > 30.0:
		candidates = [12,13,14]
	elif speed_kmh > 20.0:
		candidates = [9,10,11]
	var unused: Array[int] = []
	for candidate in candidates:
		if candidate not in passenger_used_ids:
			unused.append(candidate)
	if not unused.is_empty():
		candidates = unused
	if not candidates.is_empty():
		var chosen: int = candidates[physics_rng.randi_range(0, candidates.size() - 1)]
		_show_passenger_comment(chosen)
		passenger_used_ids.append(chosen)
		passenger_comment_count += 1
	passenger_comment_delay = [10.0,15.0,20.0,30.0][physics_rng.randi_range(0,3)]


func _show_passenger_comment(voice_id: int) -> void:
	var lines := {
		5:"Jedź szybciej, bo mi tu kurwa jajka skisną!",
		6:"Ja pierdolę, na piechotę bym szybciej doszła, ten jedzie ledwo co, taki najebany!",
		7:"Kurwa, co z tobą, ty niemoto jebany, co z tym traktorem? Jedź szybciej, kurwa!",
		8:"Ja pierdolę, jaki najebany, kurwa, ledwo jedzie!",
		9:"Lecisz jak wariat, ty pijusie, żebyś tylko czego nie rozjechał!",
		10:"Zwolnij Franek, bo mi gacie spadają, jak tak popierdalasz!",
		11:"Leć tak dalej, mój ty najebany buchaju!",
		12:"O ja pierdolę, no jajki mi potłucze!",
		13:"Tak popierdalasz Franek, że mi błoto z gumaków zwiewa!",
		14:"Jak tak będziesz leciał wariacie, to pójdziem za stodołę!",
		15:"Kurwa, jak jedziesz, baranie jeden nawalony!",
		16:"Ej Franek, co tam kurwa rozjechałeś, ty idioto, kurwa!",
		17:"Kurwa, toć to cielak! Rozjechałeś cielaka Kazika, ty pierdolony pijaku!"
	}
	var english_lines := {
		5:"Drive faster, or my eggs will fucking rot here!",
		6:"Fuck, I'd get there faster on foot. He's barely moving, drunk as hell!",
		7:"What the fuck is wrong with you, useless bastard? What's with this tractor? Drive faster!",
		8:"Fuck me, he's so drunk he can barely drive!",
		9:"You're flying like a madman, you drunk! Just don't run anything over!",
		10:"Slow down, Frank, my knickers are falling off when you tear along like that!",
		11:"Keep flying, my drunken bull!",
		12:"Oh, fuck me, he'll smash my eggs!",
		13:"You're tearing along so fast, Frank, the mud's blowing off my boots!",
		14:"If you keep flying like that, you madman, we'll go behind the barn!",
		15:"Fuck, how are you driving, you plastered idiot!",
		16:"Hey Frank, what the fuck did you run over, you idiot?",
		17:"Fuck, that's a calf! You ran over Kazik's calf, you drunken bastard!"
	}
	passenger_bubble_label.text = String((lines if language == "PL" else english_lines).get(voice_id, ""))
	_fit_plain_chat_panel(
		passenger_bubble, passenger_bubble_label,
		passenger_bubble_label.text, 470.0, 300.0, 15
	)
	passenger_bubble.visible = true
	passenger_comment_clock = 5.0
	var path := "res://assets/audio/dialogue/dialogue_%03d.ogg" % voice_id
	if language == "PL" and ResourceLoader.exists(path):
		dialogue_audio.stream = load(path)
		dialogue_audio.volume_db = BABA_DIALOGUE_VOLUME_DB
		dialogue_audio.play()


func _drink_alcohol() -> void:
	var driving := player_in_tractor and (
		absf(tractor_speed) > 0.1
		or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
		or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
		or _touch_left or _touch_right
	)
	var result: Dictionary = alcohol.drink(driving)
	drink_notice_label.text = String(result.get("notice", ""))
	drink_notice_clock = 5.0
	var quote := String(result.get("quote", ""))
	drink_quote_label.text = quote
	if not quote.is_empty():
		_fit_plain_chat_panel(
			drink_quote_panel, drink_quote_label, quote, 620.0, 300.0, 16
		)
	drink_quote_panel.visible = not quote.is_empty()
	drink_quote_clock = clampf(5.0 + quote.length() / 85.0, 5.0, 9.0) if not quote.is_empty() else 0.0
	if bool(result.get("ok", false)):
		no_drive_first_played = false
		no_drive_attempt_was_down = false
		no_drive_last_random = -1
		no_drive_voice_clock = 0.0
		if driving:
			overloaded_climb_clock = 0.0
			rollback_clock = 0.0
			breakthrough_clock = 0.0
	if bool(result.get("ok", false)) and not player_in_tractor:
		farmer.start_manual_drink(false)
	elif bool(result.get("ok", false)) and player_in_tractor:
		farmer.start_manual_drink(true)
	var audio_path := String(result.get("audio", ""))
	if not audio_path.is_empty() and ResourceLoader.exists(audio_path):
		dialogue_audio.stream = load(audio_path)
		dialogue_audio.volume_db = FARMER_DIALOGUE_VOLUME_DB
		dialogue_audio.play()


func _handle_no_drunk_drive(attempting: bool) -> void:
	if not attempting:
		no_drive_attempt_was_down = false
		return
	if no_drive_attempt_was_down and (dialogue_audio.playing or no_drive_voice_clock > 0.0):
		return
	no_drive_attempt_was_down = true
	if dialogue_audio.playing or no_drive_voice_clock > 0.0:
		return
	if not no_drive_first_played:
		no_drive_first_played = true
		no_drive_text = _tr(
			"Pierdole, na trzeźwo nie jadę, bo jeszcze wypadek będzie B-)",
			"Fuck that, I'm not driving sober — I might have an accident B-)"
		)
		var first_path := "res://assets/audio/dialogue/dialogue_018.ogg"
		if language == "PL" and ResourceLoader.exists(first_path):
			dialogue_audio.stream = load(first_path)
			dialogue_audio.volume_db = FARMER_DIALOGUE_VOLUME_DB
			dialogue_audio.play()
		else:
			no_drive_voice_clock = 4.8
		return
	var lines := [
		"Nie, nie, nie panie kolego, ja muszę sobie coś gulnąć żeby jechać, na sucho to się tak nie da pracować, he he he.",
		"No chociaż jedno małe winko, zero siedem literka i jedziemy z robotą panie kierowniku.",
		"Jak nie ma wina to idziemy do sklepu, na pewno nigdzie nie jedziemy traktorem.",
		"Ja sobie tu poczekam w traktorze na wino, a ty idź do sklepu, kup coś prima sort.",
		"Na trzeźwo to ja się boję jeździć, bo mam omamy wzrokowe, takie myszki białe widzę.",
		"Jak alkoholu nie dowiozą do sklepu, jak ja będę jeździł? Daj choć winko i jedziemy.",
		"Jak zwykłego wina nie machnę, to traktorem prosto w drzewo wjadę.",
		"Człowiek składa się z sześćdziesięciu procent płynów — może być i jabol osiem do dwunastu procent."
	]
	var english_lines := [
		"No, no, mate. I need a little swig before I drive; you can't work dry, heh heh.",
		"Just one small bottle of wine, point seven litres, and we're ready to work, boss.",
		"If there's no wine, we're going to the shop. We are definitely not driving anywhere.",
		"I'll wait here in the tractor while you go to the shop and buy something top shelf.",
		"I'm afraid to drive sober because I hallucinate and see little white mice.",
		"What if alcohol isn't delivered to the shop? How will I drive? Give me one wine and let's go.",
		"If I don't knock back ordinary wine, I'll drive this tractor straight into a tree.",
		"A person is sixty percent fluids — an eight-to-twelve-percent cheap wine will do."
	]
	var selected := physics_rng.randi_range(0, lines.size() - 1)
	if selected == no_drive_last_random:
		selected = (selected + 1 + physics_rng.randi_range(0, lines.size() - 2)) % lines.size()
	no_drive_last_random = selected
	no_drive_text = lines[selected] if language == "PL" else english_lines[selected]
	var path := "res://assets/audio/dialogue/polish/no_drunk_no_drive/no_drunk_no_drive_%03d.ogg" % (selected + 1)
	if language == "PL" and ResourceLoader.exists(path):
		dialogue_audio.stream = load(path)
		dialogue_audio.volume_db = FARMER_DIALOGUE_VOLUME_DB
		dialogue_audio.play()
	else:
		no_drive_voice_clock = clampf(no_drive_text.length() * 0.045, 4.0, 9.5)


func _touch_drink() -> void:
	_drink_alcohol()


func _touch_radio() -> void:
	audio_manager.toggle_radio()


func _touch_cargo() -> void:
	if not player_in_tractor or not cargo_action.is_empty():
		return
	if tractor_x >= FARM_SHOP_LEFT_X and tractor_x <= FARM_SHOP_RIGHT_X:
		_start_cargo_action("loading")
	elif absf(tractor_x - SALE_X) <= 90.0:
		_start_cargo_action("unloading")


func _touch_enter_exit() -> void:
	if player_in_tractor:
		_exit_tractor()
	elif absf(farmer_x - tractor_x) <= 105.0:
		_enter_tractor()


func _touch_couple() -> void:
	if not player_in_tractor or absf(tractor_speed) > 2.7:
		return
	if _can_attach_detached_trailer():
		_attach_nearest_trailer()
	else:
		_detach_last_trailer()


func _touch_rope() -> void:
	if player_in_tractor and absf(tractor_speed) <= 2.7:
		long_rope_enabled = not long_rope_enabled


func _touch_shop() -> void:
	if stripclub != null and stripclub.is_open:
		stripclub.close_club()
	elif shop_ui.visible:
		shop_ui.close_shop()
	elif _near_stripclub():
		stripclub.open_club()
	elif _is_in_farm_shop_range():
		shop_ui.open_shop(false)
	elif _near_roadside_shop():
		shop_ui.open_shop(true)


func _update_drink_bubble_position() -> void:
	if drink_quote_panel == null or not drink_quote_panel.visible:
		return
	# Każda kwestia farmera pozostaje nad ciągnikiem, także gdy farmer stoi
	# obok niego. Dymek nie zasłania wtedy ani pojazdu, ani przyczepy.
	var screen_position := _world_to_screen(tractor.position)
	drink_quote_panel.position = Vector2(
		clampf(
			screen_position.x - drink_quote_panel.size.x * 0.5,
			18.0, 1280.0 - drink_quote_panel.size.x - 18.0
		),
		clampf(
			screen_position.y - drink_quote_panel.size.y - 105.0,
			106.0, 410.0
		)
	)


func _update_passenger_bubble_position() -> void:
	if passenger_bubble == null or not passenger_bubble.visible:
		return
	var speaker_world: Vector2 = trailers[0].position if not trailers.is_empty() else tractor.position
	var screen_position := _world_to_screen(speaker_world)
	passenger_bubble.position = Vector2(
		clampf(
			screen_position.x - passenger_bubble.size.x * 0.5,
			18.0, 1280.0 - passenger_bubble.size.x - 18.0
		),
		clampf(
			screen_position.y - passenger_bubble.size.y - 118.0,
			106.0, 405.0
		)
	)


func _update_sale_bubble_position() -> void:
	if sale_bubble_panel == null or not sale_bubble_panel.visible:
		return
	var screen_position := _world_to_screen(tractor.position)
	sale_bubble_panel.position = Vector2(
		clampf(
			screen_position.x - sale_bubble_panel.size.x * 0.5,
			18.0, 1280.0 - sale_bubble_panel.size.x - 18.0
		),
		clampf(
			screen_position.y - sale_bubble_panel.size.y - 82.0,
			260.0, 430.0
		)
	)


func _position_baba_choice_panel() -> void:
	var screen_position := _world_to_screen(tractor.position)
	var panel_size := baba_choice_background.size
	var panel_position := Vector2(
		clampf(
			screen_position.x - panel_size.x * 0.5,
			18.0, 1280.0 - panel_size.x - 18.0
		),
		clampf(
			screen_position.y - panel_size.y - 132.0,
			106.0, 360.0
		)
	)
	baba_choice_background.position = panel_position
	baba_choice_panel.position = panel_position + Vector2(8.0, 8.0)


func _fit_plain_chat_panel(
	panel: ColorRect, label: Label, text: String,
	max_width: float, min_width: float, font_size: int
) -> void:
	var estimated_character_width := font_size * 0.56
	var width := clampf(
		text.length() * estimated_character_width + 16.0,
		min_width, max_width
	)
	var chars_per_line := maxi(
		1, int((width - 16.0) / estimated_character_width)
	)
	var line_count := _wrapped_line_count(text, chars_per_line)
	var height := line_count * (font_size + 6.0) + 12.0
	panel.size = Vector2(width, height)
	label.position = Vector2(8.0, 6.0)
	label.size = Vector2(width - 16.0, height - 12.0)


func _wrapped_line_count(text: String, chars_per_line: int) -> int:
	var total := 0
	for line in text.split("\n"):
		total += maxi(1, int(ceil(float(String(line).length()) / chars_per_line)))
	return maxi(1, total)


func _world_to_screen(world_position: Vector2) -> Vector2:
	return (
		(world_position - camera.position) * camera.zoom
		+ get_viewport_rect().size * 0.5
	)


func _update_wheel_slip(delta: float, grade: float, accelerating: bool) -> void:
	if _is_road_vehicle():
		wheel_slip_clock = 0.0
		wheel_slip_cooldown = 0.0
		wheelie_angle = move_toward(wheelie_angle, 0.0, delta * 0.7)
		return
	var slow_climb := accelerating and grade > 0.025 and absf(tractor_speed) / KMH_TO_PIXELS <= 16.0
	if not slow_climb:
		wheel_slip_clock = maxf(0.0, wheel_slip_clock - delta)
		wheel_slip_cooldown = maxf(0.0, wheel_slip_cooldown - delta)
		wheelie_angle = move_toward(wheelie_angle, 0.0, delta * 0.32)
		return
	if wheel_slip_clock > 0.0:
		wheel_slip_clock = maxf(0.0, wheel_slip_clock - delta)
		tractor.back_wheel_sprite.rotation += delta * (5.0 + grade * 32.0)
		var lift := deg_to_rad(6.5) * sin(PI * (1.0 - wheel_slip_clock / 0.55))
		wheelie_angle = maxf(0.0, lift)
		return
	wheel_slip_cooldown -= delta
	if wheel_slip_cooldown <= 0.0:
		wheel_slip_clock = 0.55
		wheel_slip_cooldown = physics_rng.randf_range(0.35, 1.10)


func _detach_last_trailer() -> void:
	if _attached_trailer_count() == 1 and route_actors != null and route_actors.baba_is_riding():
		boundary_notice_text = _tr(
			"Najpierw niech baba zsiądzie z przyczepy!",
			"Let the passenger get off the trailer first!"
		)
		boundary_notice_clock = 3.0
		return
	for index in range(trailer_attached.size() - 1, -1, -1):
		if trailer_attached[index]:
			trailer_attached[index] = false
			if current_vehicle_name in ["Fiat 126p", "Autosan H9-21"]:
				road_trailer_attachment_explicit = true
			return


func _can_attach_detached_trailer() -> bool:
	var towing_x := tractor_x
	var attached_count := 0
	for index in range(trailer_attached.size()):
		if trailer_attached[index]:
			towing_x = trailer_xs[index]
			attached_count += 1
	for index in range(trailer_attached.size()):
		if not trailer_attached[index] and absf((towing_x - _current_coupling_distance(attached_count)) - trailer_xs[index]) <= 115.0:
			return true
	return false


func _attach_nearest_trailer() -> void:
	var towing_x := tractor_x
	var attached_count := 0
	for index in range(trailer_attached.size()):
		if trailer_attached[index]:
			towing_x = trailer_xs[index]
			attached_count += 1
	var target_x := towing_x - _current_coupling_distance(attached_count)
	var best_index := -1
	var best_distance := INF
	for index in range(trailer_attached.size()):
		if trailer_attached[index]:
			continue
		var distance := absf(target_x - trailer_xs[index])
		if distance < best_distance and distance <= 115.0:
			best_distance = distance
			best_index = index
	if best_index >= 0:
		trailer_attached[best_index] = true
		if current_vehicle_name in ["Fiat 126p", "Autosan H9-21"]:
			road_trailer_attachment_explicit = true


func _start_cargo_action(action: String) -> void:
	var candidates := 0
	for index in range(trailers.size()):
		if not trailer_attached[index]:
			continue
		if action == "loading" and trailer_cargo[index] < 0.999:
			candidates += 1
		elif action == "unloading" and trailer_cargo[index] > 0.001:
			candidates += 1
	if candidates == 0:
		return
	if action == "unloading":
		pending_delivery_fraction = _cargo_fraction()
		# Rozładunek działa w promieniu 90 px. Dawniej zewnętrzne 10 px tej
		# strefy nie ustawiało "arrived", więc finał i tekst farmera znikały.
		if delivery_state in ["armed", "countdown", "active"]:
			delivery_state = "arrived"
			delivery_arrived = true
			tractor_speed = 0.0
			delivery_stop_notice_clock = 2.5
	cargo_action = action
	cargo_action_clock = 0.0
	cargo_action_index = 0
	_find_next_cargo_target()


func _find_next_cargo_target() -> void:
	if cargo_action_index > 0 and cargo_action_index - 1 < trailers.size():
		var previous_fraction: float = 1.0 if cargo_action == "loading" else 0.0
		trailers[cargo_action_index - 1].clear_action_visual(previous_fraction)
	while cargo_action_index < trailers.size():
		if trailer_attached[cargo_action_index]:
			if cargo_action == "loading" and trailer_cargo[cargo_action_index] < 0.999:
				return
			if cargo_action == "unloading" and trailer_cargo[cargo_action_index] > 0.001:
				return
		cargo_action_index += 1
	cargo_action = ""
	cargo_action_clock = 0.0
	if delivery_state == "idle" and _loaded_cargo_tons() > 0.01:
		delivery_state = "armed"
		delivery_armed_x = tractor_x
		hill_tip_shown = false
		delivery_time = 0.0
		delivery_arrived = false
	elif delivery_state == "arrived" and pending_delivery_fraction > 0.0:
		_complete_delivery_sale()


func _update_cargo_action(delta: float) -> void:
	if cargo_action.is_empty() or cargo_action_index >= trailers.size():
		return
	tractor_speed = 0.0
	cargo_action_clock += delta
	var trailer_data: Dictionary = VehicleCatalogScript.trailer(trailer_names[cargo_action_index])
	var action_duration := 1.35
	if trailer_data.has("action_loading"):
		action_duration = 1.01 if cargo_action == "loading" else 3.0
	var progress := clampf(cargo_action_clock / action_duration, 0.0, 1.0)
	trailer_cargo[cargo_action_index] = progress if cargo_action == "loading" else 1.0 - progress
	trailers[cargo_action_index].show_action_visual(cargo_action, progress)
	if progress >= 1.0:
		trailers[cargo_action_index].clear_action_visual(
			1.0 if cargo_action == "loading" else 0.0
		)
		cargo_action_index += 1
		cargo_action_clock = 0.0
		_find_next_cargo_target()


func _cargo_action_text() -> String:
	if cargo_action.is_empty():
		return ""
	return (
		(_tr("ŁADOWANIE PRZYCZEPY", "LOADING TRAILER") + " %d/%d") if cargo_action == "loading"
		else (_tr("ROZŁADOWYWANIE PRZYCZEPY", "UNLOADING TRAILER") + " %d/%d")
	) % [cargo_action_index + 1, _attached_trailer_count()]


func _draw() -> void:
	if tractor == null:
		return
	var towing_position: Vector2 = (
		tractor.position + tractor.rear_hitch_offset().rotated(tractor.rotation)
	)
	for index in range(trailers.size()):
		if not trailer_attached[index]:
			continue
		var unit: Node2D = trailers[index]
		var front_hitch: Vector2 = (
			unit.position + unit.front_hitch_offset().rotated(unit.rotation)
		)
		draw_line(towing_position, front_hitch, Color("#707476"), 5.0)
		towing_position = unit.position + unit.rear_hitch_offset().rotated(unit.rotation)
	if not player_in_tractor and farmer.manual_drink_phase == 1:
		var phase := Time.get_ticks_msec() * 0.004
		for index in range(5):
			var bubble_position: Vector2 = farmer.position + Vector2(
				18.0 + sin(phase + index * 1.7) * 12.0,
				-60.0 - fmod(phase * 17.0 + index * 13.0, 55.0)
			)
			draw_circle(bubble_position, 3.0 + float(index % 2), Color(0.82,0.95,1.0,0.58), false, 1.5)
	elif not player_in_tractor and farmer.manual_drink_phase == 2:
		var fart_origin: Vector2 = farmer.position + Vector2(-24.0 if farmer.facing_right else 24.0, -18.0)
		for index in range(4):
			draw_circle(
				fart_origin + Vector2((-1.0 if farmer.facing_right else 1.0) * index * 8.0, -index * 3.0),
				5.0 + index * 1.5, Color(0.46,0.63,0.25,0.26)
			)


func _update_delivery_state(delta: float) -> void:
	if delivery_state == "countdown":
		delivery_countdown = maxf(0.0, delivery_countdown - delta)
		if delivery_countdown <= 0.0:
			delivery_state = "active"
			delivery_time = 0.0
			delivery_start_notice_clock = 2.5
	elif delivery_state == "active":
		delivery_time += delta
		if absf(tractor_x - SALE_X) <= 80.0:
			delivery_state = "arrived"
			delivery_arrived = true
			tractor_speed = 0.0
			delivery_stop_notice_clock = 2.5


func _cargo_fraction() -> float:
	var capacity := 0.0
	var loaded := 0.0
	for index in range(trailer_cargo.size()):
		if not trailer_attached[index]:
			continue
		var data: Dictionary = VehicleCatalogScript.trailer(trailer_names[index])
		capacity += float(data.capacity)
		loaded += float(data.capacity) * trailer_cargo[index]
	return loaded / capacity if capacity > 0.0 else 0.0


func _calculate_delivery_bonus() -> int:
	if delivery_state == "idle":
		return 0
	var combined_multiplier := 0.0
	for index in range(trailer_names.size()):
		if trailer_attached[index]:
			var data: Dictionary = VehicleCatalogScript.trailer(trailer_names[index])
			combined_multiplier += float(data.mass_multiplier)
	if combined_multiplier <= 0.0:
		combined_multiplier = 1.0
	var cargo_fraction := pending_delivery_fraction if pending_delivery_fraction > 0.0 else _cargo_fraction()
	var remaining := maxf(0.0, 1.0 - delivery_time / 270.0)
	return maxi(0, int(round(150.0 * cargo_fraction * combined_multiplier * remaining)))


func _complete_delivery_sale() -> void:
	var bonus := _calculate_delivery_bonus()
	var reward := 100 + bonus
	money_cents += reward * 100
	best_delivery_time = minf(best_delivery_time, delivery_time)
	tractor_trip_counts[current_vehicle_name] = int(tractor_trip_counts.get(current_vehicle_name, 0)) + 1
	delivery_result_label.text = (
		(
			"Zboże dostarczono w czasie %.1fs\nRekordowy czas: %.1fs\n"
			+ "Zboże: $100 + PREMIA: $%d — Zarobek: $%d"
		) if language == "PL" else (
			"Grain delivered in %.1fs\nBest delivery time: %.1fs\n"
			+ "Grain: $100 + BONUS: $%d — Earnings: $%d"
		)
	) % [delivery_time, best_delivery_time, bonus, reward]
	delivery_result_panel.visible = true
	sale_bubble_panel.visible = true
	sale_bubble_label.text = (
		"[FARMER] " + _tr(
			"Okórwa, stać mnie na %d win!!",
			"Oh fuck, I can afford %d bottles of wine!!"
		)
	) % int(money_cents / 100)
	_fit_plain_chat_panel(
		sale_bubble_panel, sale_bubble_label,
		sale_bubble_label.text, 520.0, 320.0, 16
	)
	celebration_active = true
	celebration_clock = 0.0
	celebration_second_voice_played = false
	tractor_speed = 0.0
	player_in_tractor = false
	farmer.force_on_foot_pose(DrunkFarmerScript.FarmerState.IDLE)
	farmer_x = tractor_x + 96.0
	farmer_y = terrain.height_at(farmer_x) - 2.0
	alcohol.drunkness = 3.0
	farm_drunkness_residual = true
	alcohol.reset_trip_bonuses()
	_play_delivery_voice(21)


func _update_delivery_celebration(delta: float) -> void:
	celebration_clock += delta
	tractor_speed = 0.0
	if celebration_clock >= 3.1 and not celebration_second_voice_played:
		celebration_second_voice_played = true
		_play_delivery_voice(22)
	sale_bubble_label.text = (
		("[FARMER] " + _tr("Okórwa, stać mnie na %d win!!", "Oh fuck, I can afford %d bottles of wine!!"))
		% int(money_cents / 100)
		if celebration_clock < 3.1
		else ("[FARMER] " + _tr("Idziem w balet!!!", "Let's go partying!!!"))
	)
	_fit_plain_chat_panel(
		sale_bubble_panel, sale_bubble_label,
		sale_bubble_label.text, 520.0, 320.0, 16
	)
	var ground_y: float = terrain.height_at(farmer_x) - 2.0
	if celebration_clock < 2.34:
		var jump_phase := fmod(celebration_clock, 0.78) / 0.78
		farmer_y = ground_y - sin(PI * jump_phase) * 42.0
		farmer.set_state(DrunkFarmerScript.FarmerState.JUMP)
	else:
		farmer_y = ground_y
		farmer.set_state(DrunkFarmerScript.FarmerState.IDLE)
	if celebration_clock >= 6.0:
		_return_to_farm_after_delivery()


func _play_delivery_voice(dialogue_id: int) -> void:
	if language != "PL":
		return
	var path := "res://assets/audio/dialogue/polish/%03d[FARMER]_%s_.ogg" % [
		dialogue_id, "00013" if dialogue_id == 21 else "00016"
	]
	if ResourceLoader.exists(path):
		dialogue_audio.stream = load(path)
		dialogue_audio.volume_db = FARMER_DIALOGUE_VOLUME_DB
		dialogue_audio.play()


func _return_to_farm_after_delivery() -> void:
	celebration_active = false
	delivery_result_panel.visible = false
	sale_bubble_panel.visible = false
	delivery_state = "idle"
	delivery_time = 0.0
	delivery_arrived = false
	pending_delivery_fraction = 0.0
	tractor_x = START_X
	tractor_speed = 0.0
	var towing_x := tractor_x
	var chain_index := 0
	for index in range(trailers.size()):
		trailer_cargo[index] = 0.0
		trailers[index].set_loaded(false)
		trailer_attached[index] = true
		towing_x -= _current_coupling_distance(chain_index)
		trailer_xs[index] = towing_x
		chain_index += 1
	player_in_tractor = true
	farmer_x = tractor_x
	var previous_weather: int = weather.weather
	var next_seed: int = terrain.world_seed + 9973 + int(tractor_trip_counts.get(current_vehicle_name, 1)) * 131
	terrain.generate_world(next_seed)
	scenery.configure(terrain, next_seed)
	foreground_scenery.refresh()
	physics_rng.seed = next_seed * 811 + 330
	weather.configure(next_seed, previous_weather)
	sky.configure(next_seed)
	roadside_npcs.reset_for_route(next_seed, scenery.shop_types)
	route_actors.start_generated_route()
	passenger_comment_count = 0
	passenger_comment_delay = 12.0
	passenger_comment_clock = 0.0
	passenger_used_ids.clear()
	passenger_urgent_queue.clear()
	passenger_bubble.visible = false
	farmer_y = terrain.height_at(tractor_x)
	seed_label.text = "Mapa: seed %d" % next_seed
	dashboard.reset_temperature()
	_place_world_immediately()


func _play_countdown_voice() -> void:
	var path := "res://assets/audio/dialogue/polish/[FARMER]3-2-1-start_.ogg"
	if ResourceLoader.exists(path):
		dialogue_audio.stream = load(path)
		dialogue_audio.volume_db = FARMER_DIALOGUE_VOLUME_DB
		dialogue_audio.play()


func save_game() -> bool:
	var config := ConfigFile.new()
	# Zapis ręczny przechowuje postęp gracza, ale nigdy bieżące położenie
	# zestawu ani rozpoczęty przejazd. Każda sesja zaczyna się na farmie.
	config.set_value("economy", "money_cents", money_cents)
	config.set_value("economy", "purchased_tractors", purchased_tractors)
	config.set_value("economy", "tractor_trip_counts", tractor_trip_counts)
	config.set_value("economy", "purchased_trailer_counts", purchased_trailer_counts)
	config.set_value("economy", "active_trailer_names", active_trailer_names)
	config.set_value("economy", "current_vehicle", current_vehicle_name)
	config.set_value("farmer", "alcohol_inventory", alcohol.inventory)
	config.set_value("farmer", "selected_alcohol", alcohol.selected_type)
	config.set_value("records", "best_delivery_time", best_delivery_time)
	config.set_value("settings", "language", language)
	config.set_value(
		"settings", "fullscreen",
		DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	)
	return config.save(save_path) == OK


func is_catalog_item_demo_locked(kind: String, item_id: String) -> bool:
	if full_game_unlocked:
		return false
	if kind == "tractor":
		return int(VehicleCatalogScript.tractor(item_id).price) >= 2000
	if kind == "trailer":
		return item_id != "Trzytonowka_3t"
	return false


func unlock_full_game(code: String, persist: bool = true) -> bool:
	if code.strip_edges().to_lower() != FULL_GAME_CODE:
		return false
	full_game_unlocked = true
	if persist:
		var license_config := ConfigFile.new()
		license_config.set_value("license", "full_game_unlocked", true)
		license_config.save(license_path)
	if shop_ui != null and shop_ui.visible:
		shop_ui._refresh()
	return true


func _load_license_state() -> void:
	var license_config := ConfigFile.new()
	if license_config.load(license_path) == OK:
		full_game_unlocked = bool(
			license_config.get_value("license", "full_game_unlocked", false)
		)


func _apply_demo_catalog_limits() -> void:
	if full_game_unlocked:
		return
	if is_catalog_item_demo_locked("tractor", current_vehicle_name):
		current_vehicle_name = "Ursus C-330"
	var allowed_active: Array[String] = []
	for trailer_name in active_trailer_names:
		if (
			not is_catalog_item_demo_locked("trailer", String(trailer_name))
			and allowed_active.size() < MAX_ACTIVE_TRAILERS
		):
			allowed_active.append(String(trailer_name))
	active_trailer_names = allowed_active
	if (
		active_trailer_names.is_empty()
		and int(purchased_trailer_counts.get("Trzytonowka_3t", 0)) > 0
	):
		active_trailer_names.append("Trzytonowka_3t")


func _load_save() -> bool:
	var config := ConfigFile.new()
	if config.load(save_path) != OK:
		return false
	money_cents = int(config.get_value("economy", "money_cents", money_cents))
	purchased_tractors = Dictionary(config.get_value("economy", "purchased_tractors", purchased_tractors))
	tractor_trip_counts = Dictionary(config.get_value("economy", "tractor_trip_counts", tractor_trip_counts))
	purchased_trailer_counts = Dictionary(config.get_value("economy", "purchased_trailer_counts", purchased_trailer_counts))
	var saved_active: Array = Array(config.get_value("economy", "active_trailer_names", active_trailer_names))
	active_trailer_names.clear()
	for saved_name in saved_active:
		var trailer_name := String(saved_name)
		if VehicleCatalogScript.TRAILERS.has(trailer_name) and active_trailer_names.size() < MAX_ACTIVE_TRAILERS:
			active_trailer_names.append(trailer_name)
	current_vehicle_name = String(config.get_value("economy", "current_vehicle", current_vehicle_name))
	if not purchased_tractors.has(current_vehicle_name) or not VehicleCatalogScript.TRACTORS.has(current_vehicle_name):
		current_vehicle_name = "Ursus C-330"
	alcohol.inventory = Dictionary(config.get_value("farmer", "alcohol_inventory", alcohol.inventory))
	alcohol.selected_type = String(config.get_value("farmer", "selected_alcohol", alcohol.selected_type))
	best_delivery_time = float(config.get_value("records", "best_delivery_time", best_delivery_time))
	language = String(config.get_value("settings", "language", language))
	alcohol.language = language
	if not OS.has_feature("web"):
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_FULLSCREEN
			if bool(config.get_value("settings", "fullscreen", false))
			else DisplayServer.WINDOW_MODE_WINDOWED
		)
	# Nawet stary zapis zawierający centralę, cargo lub rozpięty zestaw nie
	# może już odtworzyć środka przejazdu.
	_reset_session_to_farm()
	return true


func _reset_session_to_farm() -> void:
	tractor_x = START_X
	tractor_speed = 0.0
	player_in_tractor = true
	farmer_x = START_X
	farmer_y = terrain.height_at(START_X)
	farmer_vy = 0.0
	long_rope_enabled = false
	loaded_cargo_state.clear()
	loaded_attached_state.clear()
	loaded_trailer_x_state.clear()
	road_trailer_attachment_explicit = false
	delivery_state = "idle"
	delivery_time = 0.0
	delivery_arrived = false
	delivery_countdown = 0.0
	delivery_armed_x = START_X
	pending_delivery_fraction = 0.0
	cargo_action = ""
	cargo_action_clock = 0.0
	cargo_action_index = 0
	farm_drunkness_residual = false
	celebration_active = false
	celebration_clock = 0.0
	saved_weather_type = -1
	saved_oil_temperature = 0.08
	alcohol.drunkness = 100.0
	alcohol.happiness = 50.0
	alcohol.permille = AlcoholSystemScript._widmark(700.0, 0.08)
	alcohol.reset_trip_bonuses()


func set_language(value: String) -> void:
	language = "ENG" if value == "ENG" else "PL"
	alcohol.language = language
	if main_menu != null:
		main_menu.refresh()
	if stripclub != null:
		stripclub.refresh_language()
	if baba_choice_panel != null and baba_choice_panel.get_child_count() >= 3:
		var choices_pl := ["1. Podwieź babę darmo", "2. Podwieź babę za wino", "3. Olej babę, jedź za nią"]
		var choices_en := ["1. Give her a free ride", "2. Give her a ride for wine", "3. Ignore her and drive on"]
		var choices := choices_pl if language == "PL" else choices_en
		for index in range(3):
			(baba_choice_panel.get_child(index) as Button).text = choices[index]


func _tr(polish: String, english: String) -> String:
	return polish if language == "PL" else english
