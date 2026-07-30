extends RefCounted
class_name AlcoholSystem

const MAX_PERMILLE := 10.0
const REFUSAL_PERMILLE := 9.0
const DIRECT_ROUTE_DISTANCE := 23690.0
const ETHANOL_DENSITY := 0.789
const FARMER_WEIGHT_KG := 100.0
const WIDMARK_MALE := 0.68

const TYPES: Dictionary = {
	"wine": {
		"pool": "WINE", "short": "JaB", "name": "Wino", "price": 100,
		"volume_ml": 700.0, "abv": 0.08, "boost": 2.0, "boost_seconds": 1.0,
		"stem": "vino"
	},
	"spirit_wine": {
		"pool": "SPIRIT_WINE", "short": "VnS", "name": "Wino na spirytusie", "price": 300,
		"volume_ml": 1000.0, "abv": 0.18, "boost": 2.5, "boost_seconds": 3.0,
		"stem": "vino_na_spirytusie"
	},
	"vodka": {
		"pool": "BENCH_VODKA", "short": "WdK", "name": "Wódka ławkowa", "price": 1000,
		"volume_ml": 500.0, "abv": 0.38, "boost": 3.0, "boost_seconds": 5.0,
		"stem": "vodka"
	},
	"moonshine": {
		"pool": "MOONSHINE", "short": "BiM", "name": "Bimber", "price": 1399,
		"volume_ml": 500.0, "abv": 0.60, "boost": 3.0, "boost_seconds": 10.0,
		"stem": "bimber"
	},
	"spirit": {
		"pool": "SALICYLIC_SPIRIT", "short": "SpiR", "name": "Spirytus", "price": 3000,
		"volume_ml": 250.0, "abv": 0.90, "boost": 3.5, "boost_seconds": 5.0,
		"stem": "spiryt"
	}
}

var inventory: Dictionary = {
	"wine": 10, "spirit_wine": 0, "vodka": 0, "moonshine": 0, "spirit": 0
}
var selected_type := "wine"
var drunkness := 100.0
var happiness := 50.0
var permille := _widmark(700.0, 0.08)
var trip_horsepower_bonus := 0.0
var trip_decay_multiplier := 1.0
var trip_walking_multiplier := 1.0
var stable_walking := false
var boost_multiplier := 1.0
var boost_start := 1.0
var boost_target := 1.0
var boost_ramp := 0.0
var boost_time := 0.0
var quote_pools: Dictionary = {}
var last_quote: Dictionary = {}
var rng := RandomNumberGenerator.new()
var language := "PL"


func _init() -> void:
	rng.seed = 3302026
	var file := FileAccess.open("res://data/drink_quotes.json", FileAccess.READ)
	if file != null:
		var parsed = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			quote_pools = parsed


func update(delta: float, travelled_distance: float) -> void:
	if travelled_distance > 0.0 and drunkness > 0.0:
		var loss := travelled_distance * 97.0 / DIRECT_ROUTE_DISTANCE * trip_decay_multiplier
		drunkness = maxf(0.0, drunkness - loss)
	_update_happiness_cap()

	if permille > 0.0:
		var reference_distance_per_second := 120.0
		var drunk_loss_per_second := reference_distance_per_second * 97.0 / DIRECT_ROUTE_DISTANCE * trip_decay_multiplier
		var permille_loss_per_second := drunk_loss_per_second / 100.0 * MAX_PERMILLE * 2.0
		permille = maxf(0.0, permille - permille_loss_per_second * delta)

	if boost_ramp > 0.0:
		boost_ramp = maxf(0.0, boost_ramp - delta)
		var progress := 1.0 - boost_ramp / 2.0
		var smooth := progress * progress * (3.0 - 2.0 * progress)
		boost_multiplier = lerpf(boost_start, boost_target, smooth)
	elif boost_time > 0.0:
		boost_time = maxf(0.0, boost_time - delta)
		boost_multiplier = boost_target
		if boost_time <= 0.0:
			boost_multiplier = 1.0
			boost_target = 1.0
			boost_start = 1.0


func drink(actively_driving: bool) -> Dictionary:
	var type := selected_type
	if int(inventory.get(type, 0)) <= 0:
		type = _most_valuable_owned()
		if type.is_empty():
			return {"ok": false, "notice": _tr(
				"Nie masz żadnego alkoholu — kup go w sklepie [F]!",
				"You have no alcohol — buy some in the shop [F]!"
			)}
		selected_type = type
	if permille >= REFUSAL_PERMILLE:
		return {
			"ok": false,
			"quote": _tr(
				"Chłopie, ja już mam tyle wypite, że ledwo widze, daj chwilke odsappnąć, bo będzie zgon",
				"Mate, I've drunk so much I can barely see. Let me catch my breath or I'll drop dead."
			)
		}

	var overdrinking := drunkness >= 90.0
	inventory[type] = int(inventory[type]) - 1
	if type == "spirit_wine":
		trip_horsepower_bonus += 10.0
		stable_walking = true
		trip_decay_multiplier = minf(trip_decay_multiplier, 0.50)
		happiness = 100.0
	elif type == "vodka":
		trip_horsepower_bonus += 30.0
		stable_walking = true
		trip_walking_multiplier = maxf(1.30, trip_walking_multiplier)
		trip_decay_multiplier = minf(trip_decay_multiplier, 0.50)
		happiness = 100.0
	elif type == "moonshine":
		stable_walking = true
		trip_decay_multiplier = minf(trip_decay_multiplier, 1.0 / 3.0)
		happiness = 100.0
	elif type == "spirit":
		stable_walking = true
		trip_decay_multiplier = minf(trip_decay_multiplier, 0.25)
		happiness = 100.0

	var data: Dictionary = TYPES[type]
	permille = minf(MAX_PERMILLE, permille + _widmark(float(data.volume_ml), float(data.abv)))
	drunkness = 100.0
	if type == "wine":
		if overdrinking:
			happiness = 75.0 if happiness <= 50.0 else 100.0
		else:
			happiness = maxf(50.0, happiness)

	if actively_driving:
		boost_start = boost_multiplier
		boost_target = float(data.boost)
		boost_ramp = 2.0
		boost_time = float(data.boost_seconds)

	var quote_info := _random_quote(type)
	var english_names := {
		"wine":"Wine", "spirit_wine":"Fortified wine", "vodka":"Bench vodka",
		"moonshine":"Moonshine", "spirit":"Salicylic spirit"
	}
	var drink_name: String = String(data.name) if language == "PL" else String(english_names[type])
	var notice := _tr("%s wypite! NapitY: 100%%", "%s consumed! DRUNK: 100%%") % drink_name
	if type == "spirit_wine" or type == "vodka":
		notice = _tr(
			"Twój traktor na ten przejazd ma %d koni więcej",
			"Your tractor has %d extra horsepower for this trip"
		) % int(trip_horsepower_bonus)
	if actively_driving:
		notice += _tr(
			" | BOOST x%.1f / %.0fs (narasta 2s)",
			" | BOOST x%.1f / %.0fs (ramps for 2s)"
		) % [float(data.boost), float(data.boost_seconds)]
	return {
		"ok": true, "type": type, "notice": notice,
		"quote": String(quote_info.text), "audio": String(quote_info.audio)
	}


func buy(type: String, available_money_cents: int) -> Dictionary:
	if not TYPES.has(type):
		return {"ok": false, "money": available_money_cents}
	var price := int(TYPES[type].price)
	if available_money_cents < price:
		return {"ok": false, "money": available_money_cents}
	inventory[type] = int(inventory.get(type, 0)) + (4 if type == "spirit" else 1)
	selected_type = type
	return {"ok": true, "money": available_money_cents - price}


func select(type: String) -> void:
	if TYPES.has(type):
		selected_type = type


func reset_trip_bonuses() -> void:
	trip_horsepower_bonus = 0.0
	trip_decay_multiplier = 1.0
	trip_walking_multiplier = 1.0
	stable_walking = false
	boost_multiplier = 1.0
	boost_target = 1.0
	boost_start = 1.0
	boost_ramp = 0.0
	boost_time = 0.0


func walking_speed_multiplier() -> float:
	var happiness_multiplier := 1.4 if happiness > 75.0 else (1.2 if happiness > 50.0 else 1.0)
	return happiness_multiplier * trip_walking_multiplier


func _update_happiness_cap() -> void:
	if drunkness <= 0.0:
		happiness = 0.0
	elif drunkness <= 50.0:
		var cap := ceilf(drunkness / 10.0) * 10.0
		happiness = minf(happiness, cap)


func _most_valuable_owned() -> String:
	var best := ""
	var best_price := -1
	for type in TYPES:
		if int(inventory.get(type, 0)) > 0 and int(TYPES[type].price) > best_price:
			best = String(type)
			best_price = int(TYPES[type].price)
	return best


func _random_quote(type: String) -> Dictionary:
	var data: Dictionary = TYPES[type]
	var pool_name := String(data.pool)
	var pool: Array = quote_pools.get(pool_name, [])
	if pool.is_empty():
		return {"text": "", "audio": ""}
	var previous := int(last_quote.get(type, -1))
	var selected := rng.randi_range(0, pool.size() - 1)
	if pool.size() > 1 and selected == previous:
		selected = (selected + 1 + rng.randi_range(0, pool.size() - 2)) % pool.size()
	last_quote[type] = selected
	var voice_number := selected + 1
	if type == "wine":
		voice_number = selected + 22 if selected < 4 else selected - 3
	elif type == "spirit_wine":
		voice_number = selected + 14 if selected < 8 else selected - 7
	var audio := "res://assets/audio/dialogue/polish/alcohol/%s_%03d.ogg" % [
		String(data.stem), voice_number
	]
	var quote: Dictionary = pool[selected]
	return {"text": String(quote.pl if language == "PL" else quote.en), "audio": audio if language == "PL" else ""}


func _tr(polish: String, english: String) -> String:
	return polish if language == "PL" else english


static func _widmark(volume_ml: float, abv: float) -> float:
	var ethanol_grams := maxf(0.0, volume_ml) * maxf(0.0, abv) * ETHANOL_DENSITY
	return ethanol_grams / (FARMER_WEIGHT_KG * WIDMARK_MALE)
