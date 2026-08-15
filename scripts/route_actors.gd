extends Node2D
class_name RouteActors

const GridActorScript := preload("res://scripts/grid_actor.gd")
const WORLD_WIDTH := 24000.0
const SILO_X := 70.0
const SALE_X := WORLD_WIDTH - 100.0
const TRACTOR_VISUAL_LENGTH := 174.0

enum HitState { WALKING, RUNNING, HIT, LYING, CRUSHING, DEAD }

var game
var terrain
var shop_positions: Array[float] = []
var first_route_active := true

var baba
var baba_x := 0.0
var baba_running := false
var baba_waving := false
var baba_mode := "road"

var calf
var calf_x := 0.0
var calf_state := HitState.WALKING
var calf_impact_direction := 1
var calf_phase_clock := 0.0
var calf_phase_step := 0

var deer
var deer_x := 0.0
var deer_state := HitState.WALKING
var deer_impact_direction := 1
var deer_phase_clock := 0.0
var deer_phase_step := 0

var hen
var hen_x := 0.0
var hen_speed := 18.0
var hen_running := false

var maluch
var maluch_x := 0.0
var maluch_active := false
var maluch_triggered := false

var autosan
var autosan_x := 0.0
var autosan_active := false
var autosan_triggered := false


func configure(game_node, route_terrain, stores: Array[float]) -> void:
	game = game_node
	terrain = route_terrain
	shop_positions = stores.duplicate()


func _ready() -> void:
	var route_length := SALE_X - SILO_X
	baba_x = (SILO_X + shop_positions[0]) * 0.5
	calf_x = SILO_X + route_length * 0.5
	hen_x = SILO_X + route_length * 0.30
	deer_x = SILO_X + route_length * (4.0 / 7.0)

	baba = _spawn_actor(
		"Baba", "res://assets/people/baba_spaced.png",
		Vector2i(540, 540), [9, 8, 9], 0.205, 3
	)
	calf = _spawn_actor(
		"Calf", "res://assets/animals/cielak_spaced.png",
		Vector2i(220, 190), [6, 6, 7, 7], 0.45, 1
	)
	deer = _spawn_actor(
		"Deer", "res://assets/animals/jelen_spaced.png",
		Vector2i(220, 190), [6, 6, 7, 7], 0.50, 1
	)
	hen = _spawn_actor(
		"Hen", "res://assets/animals/kura_spaced.png",
		Vector2i(280, 240), [5, 6, 5], 0.29, 1
	)
	maluch = _spawn_actor(
		"MaluchWithCow", "res://assets/vehicles/npc/maluch_z_krowa_spaced.png",
		Vector2i(403, 205), [2, 2, 2, 1], 0.42, 0
	)
	maluch.visible = false
	autosan = _spawn_actor(
		"PassingAutosan", "res://assets/vehicles/npc/autosan_spaced.png",
		Vector2i(298, 172), [2, 2, 2], 1.0, 0, 28.0
	)
	autosan.visible = false


func _spawn_actor(
	node_name: String,
	path: String,
	frame_size: Vector2i,
	rows: Array,
	scale_value: float,
	layer: int,
	padding: float = 0.0
):
	var actor := GridActorScript.new()
	actor.configure(path, frame_size, rows, scale_value, padding)
	actor.name = node_name
	actor.z_index = layer
	add_child(actor)
	return actor


func _physics_process(delta: float) -> void:
	if game == null or terrain == null:
		return
	_update_baba(delta)
	_update_hen(delta)
	_update_hit_animal(calf, true, delta)
	_update_hit_animal(deer, false, delta)
	_update_passing_vehicles(delta)


func _update_baba(delta: float) -> void:
	if not first_route_active:
		baba.visible = false
		return
	var player_x: float = game.tractor_x if game.player_in_tractor else game.farmer_x
	var distance: float = baba_x - player_x
	if game.has_method("is_baba_dialogue_active") and game.is_baba_dialogue_active():
		baba.z_index = 14
		baba.position = Vector2(baba_x, terrain.height_at(baba_x))
		baba.set_animation([9, 10, 11], 0.32)
		baba.update_animation(delta)
		return
	if baba_mode == "following":
		if game.player_in_tractor:
			baba_mode = "boarding"
		else:
			baba.z_index = 14
			baba_x = move_toward(baba_x, game.farmer_x, 42.0 * delta)
			baba.position = Vector2(baba_x, terrain.height_at(baba_x))
			baba.set_facing(game.farmer_x >= baba_x)
			baba.set_animation([0, 1, 2, 3, 4, 5, 8], 0.16)
			baba.update_animation(delta)
			return
	if baba_mode == "boarding":
		baba.visible = true
		baba.rotation = 0.0
		baba.z_index = 3
		var boarding_x := _baba_boarding_x()
		baba_x = move_toward(baba_x, boarding_x, 48.0 * delta)
		baba.position = Vector2(baba_x, terrain.height_at(baba_x))
		baba.set_facing(boarding_x >= baba_x)
		baba.set_animation([0, 1, 2, 3, 4, 5, 8], 0.15)
		baba.update_animation(delta)
		if absf(baba_x - boarding_x) <= 8.0:
			baba_mode = "riding"
			baba.set_art_scale(0.143)
			baba.visible = _baba_carrier_mode() != "bus"
		return
	if baba_mode == "riding":
		if game.cargo_action == "unloading" and absf(game.tractor_x - SALE_X) <= 90.0:
			baba_mode = "departing"
			baba.visible = true
			baba.set_art_scale(0.205)
			baba_x = game.tractor_x + TRACTOR_VISUAL_LENGTH * 0.5 + 22.0
		else:
			var carrier_mode := _baba_carrier_mode()
			if carrier_mode == "bus":
				# W Autosanie pasażerka siedzi wewnątrz kabiny pasażerskiej.
				baba.visible = false
				baba.position = game.tractor.position
				return
			baba.visible = true
			if carrier_mode == "fiat_trailer":
				baba.position = game.tractor.integrated_trailer_passenger_world_position()
				baba.rotation = game.tractor.integrated_trailer_world_rotation()
			else:
				var trailer_index := _first_attached_trailer_index()
				if trailer_index < 0:
					baba.position = game.tractor.position + Vector2(-48.0, -24.0)
					baba.rotation = game.tractor.rotation
				else:
					var unit = game.trailers[trailer_index]
					var local_offset := Vector2(38.0, -29.0).rotated(unit.rotation)
					baba.position = unit.position + local_offset
					baba.rotation = unit.rotation
			# Cargo jest poziom niżej, burta przyczepy i ciągnik poziom wyżej.
			baba.z_index = 6
			baba.set_facing(true)
			baba.set_animation([17, 18, 19, 20, 21, 22, 23, 24, 25], 0.48)
			baba.update_animation(delta)
			return
	if baba_mode == "departing":
		baba.visible = true
		baba.rotation = 0.0
		baba.z_index = 14
		baba_x += 18.0 * delta
		baba.position = Vector2(baba_x, terrain.height_at(baba_x))
		baba.set_facing(true)
		baba.set_animation([0, 1, 2, 3, 4, 5, 8], 0.22)
		baba.update_animation(delta)
		return
	if baba_mode == "ignored":
		baba.z_index = 3
		baba_x += 18.0 * delta
		baba.position = Vector2(baba_x, terrain.height_at(baba_x))
		baba.set_animation([0, 1, 2, 3, 4, 5, 8], 0.22)
		baba.update_animation(delta)
		return
	var vehicle_near: bool = game.player_in_tractor and absf(distance) <= TRACTOR_VISUAL_LENGTH * 0.5
	var farmer_near: bool = not game.player_in_tractor and absf(distance) <= TRACTOR_VISUAL_LENGTH
	if not game.player_in_tractor:
		baba_running = false
	elif not baba_running and vehicle_near:
		baba_running = true
	elif baba_running and absf(distance) >= TRACTOR_VISUAL_LENGTH * 2.1:
		baba_running = false
	baba_waving = (
		game.player_in_tractor and absf(distance) >= TRACTOR_VISUAL_LENGTH * 2.0
		and absf(game.tractor_speed) < 8.0
	)
	if farmer_near:
		baba.z_index = 14
		if absf(distance) <= 48.0 and game.has_method("start_baba_dialogue"):
			game.start_baba_dialogue()
			return
		baba_x = move_toward(baba_x, game.farmer_x, 28.0 * delta)
		baba.set_animation([0, 1, 2, 3, 4, 5, 8], 0.18)
	elif baba_running:
		baba.z_index = 3
		baba_x += 60.0 * delta
		baba.set_animation([12, 13, 14, 15, 16], 0.10)
	elif baba_waving:
		baba.z_index = 3
		baba.set_animation([6, 7], 0.28)
	else:
		baba.z_index = 3
		baba_x += 18.0 * delta
		baba.set_animation([0, 1, 2, 3, 4, 5, 8], 0.22)
	baba_x = clampf(baba_x, 18.0, WORLD_WIDTH + 650.0)
	baba.position = Vector2(baba_x, terrain.height_at(baba_x))
	baba.set_facing(true)
	baba.update_animation(delta)


func _baba_carrier_mode() -> String:
	if game.current_vehicle_name == "Autosan H9-21":
		return "bus"
	if game.current_vehicle_name == "Fiat 126p" and game.tractor.has_integrated_trailer():
		return "fiat_trailer"
	return "farm_trailer"


func _first_attached_trailer_index() -> int:
	for index in range(game.trailer_attached.size()):
		if game.trailer_attached[index]:
			return index
	return -1


func _baba_boarding_x() -> float:
	var carrier_mode := _baba_carrier_mode()
	if carrier_mode == "bus":
		# Przednie drzwi Autosana znajdują się po prawej stronie grafiki.
		return game.tractor.to_global(Vector2(100.0, 0.0)).x
	if carrier_mode == "fiat_trailer":
		return game.tractor.integrated_trailer_passenger_world_position().x
	var trailer_index := _first_attached_trailer_index()
	if trailer_index >= 0:
		return game.trailer_xs[trailer_index] + 38.0
	return game.tractor_x - 48.0


func _update_hen(delta: float) -> void:
	var tractor_front: float = game.tractor_x + TRACTOR_VISUAL_LENGTH * 0.5
	var distance_from_front: float = hen_x - tractor_front
	hen_running = distance_from_front <= TRACTOR_VISUAL_LENGTH * 2.0
	var vehicle_pixels_per_second := absf(game.tractor_speed)
	var target_speed := maxf(180.0, vehicle_pixels_per_second + 72.0) if hen_running else 18.0
	var acceleration := 235.0 if hen_running else 45.0
	if hen_running and hen_speed < target_speed:
		hen_speed = target_speed
	else:
		hen_speed = move_toward(hen_speed, target_speed, acceleration * delta)
	hen_x += hen_speed * delta
	if hen_running:
		hen_x = maxf(hen_x, tractor_front + TRACTOR_VISUAL_LENGTH * 0.5)
	hen_x = clampf(hen_x, 40.0, WORLD_WIDTH + 800.0)
	hen.position = Vector2(hen_x, terrain.height_at(hen_x))
	hen.set_facing(true)
	hen.set_animation([5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15] if hen_running else [0, 1, 2, 3, 4], 0.075 if hen_running else 0.18)
	hen.update_animation(delta)


func _update_hit_animal(actor, is_calf: bool, delta: float) -> void:
	if not first_route_active and is_calf:
		actor.visible = false
		return
	actor.visible = true
	var state: HitState = calf_state if is_calf else deer_state
	var actor_x: float = calf_x if is_calf else deer_x
	var phase_clock: float = calf_phase_clock if is_calf else deer_phase_clock
	var phase_step: int = calf_phase_step if is_calf else deer_phase_step
	var run_speed := 90.0 if is_calf else 135.0
	var walk_duration := 0.20 if is_calf else 0.17
	var scale_sequence: Array

	if state == HitState.HIT:
		phase_clock += delta
		if phase_clock >= 0.055:
			phase_clock -= 0.055
			phase_step += 1
			if phase_step >= 11:
				state = HitState.LYING
				phase_step = 0
		scale_sequence = [12 + mini(phase_step, 10)]
	elif state == HitState.LYING:
		scale_sequence = [23]
		var passed: bool = game.tractor_x >= actor_x if game.tractor_speed >= 0.0 else game.tractor_x <= actor_x
		if passed and absf(game.tractor_x - actor_x) <= TRACTOR_VISUAL_LENGTH * 2.2:
			state = HitState.CRUSHING
			phase_step = 0
			phase_clock = 0.0
	elif state == HitState.CRUSHING:
		phase_clock += delta
		if phase_clock >= 0.13:
			phase_clock -= 0.13
			phase_step += 1
			if phase_step >= 3:
				state = HitState.DEAD
				phase_step = 2
		scale_sequence = [23 + mini(phase_step, 2)]
	elif state == HitState.DEAD:
		scale_sequence = [25]
	else:
		if absf(actor_x - game.tractor_x) <= TRACTOR_VISUAL_LENGTH:
			state = HitState.RUNNING
			actor.set_facing(actor_x >= game.tractor_x)
		else:
			state = HitState.WALKING
			actor.set_facing(true)
		var moving_right: bool = actor.facing_right
		actor_x += (1.0 if moving_right else -1.0) * (run_speed if state == HitState.RUNNING else 18.0) * delta
		scale_sequence = [6, 7, 8, 9, 10, 11] if state == HitState.RUNNING else [0, 1, 2, 3, 4, 5]
		var touches := absf(game.tractor_speed) > 15.0 and absf(actor_x - game.tractor_x) <= TRACTOR_VISUAL_LENGTH * 0.49
		if touches:
			state = HitState.HIT
			phase_clock = 0.0
			phase_step = 0
			scale_sequence = [12]
			if game.has_method("award_animal_bonus"):
				game.award_animal_bonus()
			if game.has_method("animal_was_hit"):
				game.animal_was_hit(is_calf)

	actor_x = clampf(actor_x, 40.0, WORLD_WIDTH - 40.0)
	actor.position = Vector2(actor_x, terrain.height_at(actor_x) + 10.0 * (0.45 if is_calf else 0.50))
	actor.set_animation(scale_sequence, 0.085 if state == HitState.RUNNING else walk_duration)
	actor.update_animation(delta)

	if is_calf:
		calf_x = actor_x
		calf_state = state
		calf_phase_clock = phase_clock
		calf_phase_step = phase_step
	else:
		deer_x = actor_x
		deer_state = state
		deer_phase_clock = phase_clock
		deer_phase_step = phase_step


func _update_passing_vehicles(delta: float) -> void:
	var delivery_active: bool = game._loaded_cargo_tons() > 0.01 and game.tractor_x > SILO_X + 70.0
	if not maluch_triggered and delivery_active:
		maluch_x = SILO_X + (shop_positions[0] - SILO_X) * 0.68
		maluch_triggered = true
		maluch_active = true
		maluch.visible = true
	if maluch_active:
		maluch_x -= 132.0 * delta
		maluch.position = Vector2(maluch_x, terrain.height_at(maluch_x))
		# Arkusz jest już narysowany w lewo, czyli zgodnie z kierunkiem jazdy.
		maluch.set_facing(true)
		maluch.set_animation([0, 1, 2, 3, 4, 5, 6], 0.18)
		maluch.update_animation(delta)
		if maluch_x < -300.0:
			maluch_active = false
			maluch.visible = false

	if not autosan_triggered and delivery_active and game.tractor_x >= shop_positions[1] + TRACTOR_VISUAL_LENGTH * 0.20:
		autosan_x = shop_positions[2] - TRACTOR_VISUAL_LENGTH
		autosan_triggered = true
		autosan_active = true
		autosan.visible = true
	if autosan_active:
		autosan_x -= 118.0 * delta
		autosan.position = Vector2(autosan_x, terrain.height_at(autosan_x))
		# Autosan również fabrycznie patrzy w lewo.
		autosan.set_facing(true)
		autosan.set_animation([0, 1, 2, 3, 4, 5], 0.17)
		autosan.update_animation(delta)
		if autosan_x <= shop_positions[1]:
			autosan_active = false
			autosan.visible = false


func tractor_speed_limit_kmh() -> float:
	return 10.0 if baba_running else INF


func set_baba_choice(choice: int) -> void:
	if choice == 3:
		baba_mode = "ignored"
	else:
		baba_mode = "following"


func baba_is_riding() -> bool:
	return baba_mode == "riding"


func start_generated_route() -> void:
	first_route_active = false
	baba.visible = false
	calf.visible = false
	deer_x = SILO_X + (SALE_X - SILO_X) * (4.0 / 7.0)
	deer_state = HitState.WALKING
	deer_phase_clock = 0.0
	deer_phase_step = 0
	deer.visible = true
	maluch.visible = false
	autosan.visible = false
	maluch_active = false
	autosan_active = false
	maluch_triggered = true
	autosan_triggered = true
	hen.visible = true
	hen_x = SILO_X + (SALE_X - SILO_X) * 0.30
	hen_speed = 18.0
