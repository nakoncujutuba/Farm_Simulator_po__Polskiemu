extends Node2D

const GridActorScript := preload("res://scripts/grid_actor.gd")
const GIRL_PATHS := [
	"res://assets/shops/bruneta_sklep_1_spaced.png",
	"res://assets/shops/blondi_sklep2_spaced.png",
	"res://assets/shops/ruda_sklep_3_spaced.png"
]
const STORK_PATHS := [
	"res://assets/animals/drunk_bocian2_1_spaced.png",
	"res://assets/animals/drunk_bocian2_2_spaced.png"
]
const TRACTOR_LENGTH := 174.0
const MIETEK_VOMIT_FRAMES := [1, 2, 3, 4, 5, 8, 10, 8, 5, 3]

var game
var terrain
var shops: Array[float] = []
var shop_types: Array[int] = []
var girls: Array = []
var girl_xs: Array[float] = []
var girl_inside: Array[bool] = []
var girl_running: Array[bool] = []
var girl_purchase_clocks: Array[float] = []
var mietek
var mietek_shop := 0
var stork
var stork_flight
var stork_shop := 0
var stork_x := 0.0
var stork_flying := false
var stork_direction := -1.0
var rng := RandomNumberGenerator.new()


func configure(game_node, route_terrain, shop_positions: Array[float], types: Array[int], seed_value: int) -> void:
	game = game_node
	terrain = route_terrain
	shops = shop_positions.duplicate()
	shop_types = types.duplicate()
	rng.seed = seed_value * 401 + 19


func _ready() -> void:
	for index in range(shops.size()):
		var shop_type := shop_types[index]
		var row_layouts := [[4,4,4], [6,5,4], [6,5,6]]
		var keeper_scale := (0.235 if shop_type == 0 else 0.31) * 1.20
		var girl: Node2D = _actor(
			"Shopkeeper_%d" % (index + 1), GIRL_PATHS[shop_type],
			Vector2i(300,450), row_layouts[shop_type], keeper_scale, 6
		)
		girls.append(girl)
		girl_xs.append(shops[index] - TRACTOR_LENGTH * 2.0)
		girl_inside.append(false)
		girl_running.append(false)
		girl_purchase_clocks.append(0.0)
	mietek_shop = rng.randi_range(0, shops.size() - 1)
	mietek = _actor(
		"Mietek", "res://assets/shops/mietek_spaced.png",
		Vector2i(300,450), [4,2,3,3], 0.31, 7
	)
	stork_shop = rng.randi_range(0, shops.size() - 1)
	stork_x = shops[stork_shop]
	stork = _actor(
		"DrunkRoofStorkSign", STORK_PATHS[1],
		Vector2i(561,531), [4,4,4,4], 0.17, 8
	)
	stork_flight = _actor(
		"DrunkRoofStorkFlight", STORK_PATHS[0],
		Vector2i(521,537), [4,4,4,3], 0.17, 8
	)
	stork_flight.visible = false


func _actor(node_name: String, path: String, frame_size: Vector2i, rows: Array, scale_value: float, layer: int):
	var actor := GridActorScript.new()
	actor.configure(path, frame_size, rows, scale_value)
	actor.name = node_name
	actor.z_index = layer
	add_child(actor)
	return actor


func _physics_process(delta: float) -> void:
	if game == null:
		return
	_update_girls(delta)
	_update_mietek(delta)
	_update_stork(delta)


func _update_girls(delta: float) -> void:
	var target_x: float = game.farmer_x
	if game.player_in_tractor:
		var front_reach: float = maxf(
			72.0, float(game.current_vehicle_data.get("full_width", 289.0)) * 0.30
		)
		target_x = game.tractor_x + front_reach * (1.0 if game.tractor_speed >= 0.0 else -1.0)
	for index in range(girls.size()):
		var girl = girls[index]
		var shop_type: int = shop_types[index]
		# Prawe dolne okno każdego PNG ma inny środek. Pozycja Y kotwiczy
		# klatkę tak, aby rzeczywista głowa była przy górnej krawędzi okna.
		var window_x_offsets := [62.0, 62.0, 56.0]
		var window_y_offsets := [8.0, 2.0, 12.0]
		var window_x: float = shops[index] + window_x_offsets[shop_type]
		var window_y: float = terrain.height_at(shops[index]) + window_y_offsets[shop_type]
		var display_frames: Array = [0,1,2,3] if shop_type == 0 else [6,7,8,9,10]
		var outside_frames: Array = [4,5,6,7,8,9] if shop_type == 0 else [0,1,2,3,4,5]
		var approach_frames: Array = [8,9] if shop_type == 0 else ([11,12] if shop_type == 1 else [12,13,14])
		var celebration_frames: Array = [8,9,10,11] if shop_type == 0 else ([11,12,13,14] if shop_type == 1 else [11,12,13,14,15,16])
		girl_purchase_clocks[index] = maxf(0.0, girl_purchase_clocks[index] - delta)
		if girl_purchase_clocks[index] > 0.0:
			girl.z_index = -13
			girl.position = Vector2(window_x, window_y)
			girl.set_animation(celebration_frames, 0.14)
			girl.update_animation(delta)
			continue
		if girl_inside[index]:
			girl.z_index = -13
			girl.position = Vector2(window_x, window_y)
			girl.set_animation(display_frames, 0.36)
			girl.update_animation(delta)
			continue
		var distance := absf(target_x - girl_xs[index])
		girl.z_index = 6
		if distance <= TRACTOR_LENGTH * 2.0:
			girl_running[index] = true
		if girl_running[index]:
			girl_xs[index] = move_toward(girl_xs[index], window_x, 35.0 * 6.0 * delta)
			girl.set_facing(true)
			girl.set_animation(approach_frames, 0.12)
			if absf(girl_xs[index] - window_x) < 5.0:
				girl_inside[index] = true
				girl_running[index] = false
		else:
			girl.set_animation(outside_frames, 0.19)
			girl.set_facing(int(Time.get_ticks_msec() / 1300) % 2 == 0)
		var ground: float = terrain.height_at(girl_xs[index])
		# Punkt stóp jest zawsze związany z proceduralnym terenem.
		girl.position = Vector2(girl_xs[index], ground)
		girl.update_animation(delta)


func _update_mietek(delta: float) -> void:
	var x := shops[mietek_shop] - 122.0
	var target_x: float = game.tractor_x if game.player_in_tractor else game.farmer_x
	mietek.position = Vector2(x, terrain.height_at(x))
	if absf(target_x - x) < TRACTOR_LENGTH * 1.5:
		# Dokładna pełna sekwencja ze stabilnej wersji Windows. Pomija klatki
		# arkusza, które są przejściowe lub puste i powodowały znikanie Mietka.
		mietek.set_animation(MIETEK_VOMIT_FRAMES, 0.19)
	else:
		mietek.set_animation([1], 0.62)
	mietek.update_animation(delta)


func _update_stork(delta: float) -> void:
	var shop_x := shops[stork_shop]
	if not stork_flying:
		var sway := sin(Time.get_ticks_msec() * 0.0017) * 64.0
		stork_x = shop_x + sway
		stork.position = Vector2(stork_x, terrain.height_at(shop_x) - 262.0 + absf(sin(Time.get_ticks_msec() * 0.003)) * 6.0)
		stork.set_facing(cos(Time.get_ticks_msec() * 0.0017) >= 0.0)
		stork.visible = true
		stork_flight.visible = false
		stork.set_animation([0,1,2,3,4,5,8,9], 0.24)
		if game.tractor_x > shop_x + TRACTOR_LENGTH * 0.4:
			stork_flying = true
			stork_direction = -1.0 if game.tractor_speed >= 0.0 else 1.0
	else:
		stork_x += stork_direction * 145.0 * delta
		stork.visible = false
		stork_flight.visible = true
		stork_flight.position.x = stork_x
		stork_flight.position.y = stork.position.y - 76.0 * delta
		stork.position = stork_flight.position
		stork_flight.set_facing(stork_direction > 0.0)
		stork_flight.set_animation([0,1,2,3,4,5,6,7,8,9,10,11,12,13,14], 0.11)
	if stork_flying:
		stork_flight.update_animation(delta)
	else:
		stork.update_animation(delta)


func reset_for_route(seed_value: int, types: Array[int]) -> void:
	rng.seed = seed_value * 401 + 19
	shop_types = types.duplicate()
	mietek_shop = rng.randi_range(0, shops.size() - 1)
	stork_shop = rng.randi_range(0, shops.size() - 1)
	stork_x = shops[stork_shop]
	stork_flying = false
	for index in range(girls.size()):
		var shop_type: int = shop_types[index]
		var layouts := [[4,4,4], [6,5,4], [6,5,6]]
		var keeper_scale := (0.235 if shop_type == 0 else 0.31) * 1.20
		girls[index].reconfigure(
			GIRL_PATHS[shop_type], Vector2i(300,450), layouts[shop_type], keeper_scale
		)
		girl_xs[index] = shops[index] - TRACTOR_LENGTH * 2.0
		girl_inside[index] = false
		girl_running[index] = false
		girl_purchase_clocks[index] = 0.0
	stork.visible = true
	stork_flight.visible = false


func play_purchase_animation(player_x: float) -> void:
	var best := -1
	var best_distance := INF
	for index in range(shops.size()):
		var distance := absf(player_x - shops[index])
		if distance < best_distance:
			best_distance = distance
			best = index
	if best >= 0 and best_distance <= 260.0:
		girl_inside[best] = true
		girl_running[best] = false
		girl_purchase_clocks[best] = 3.0
