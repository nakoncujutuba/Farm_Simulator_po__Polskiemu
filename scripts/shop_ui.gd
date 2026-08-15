extends Control
class_name ShopUi

const Catalog := preload("res://scripts/vehicle_catalog.gd")
const Alcohol := preload("res://scripts/alcohol_system.gd")
const PreviewScript := preload("res://scripts/shop_item_preview.gd")
const UiStyleScript := preload("res://scripts/ui_style.gd")

const ALCOHOL_EN := {
	"wine": "Wine", "spirit_wine": "Fortified wine",
	"vodka": "Bench vodka", "moonshine": "Moonshine",
	"spirit": "Salicylic spirit"
}

var game
var roadside_only := false
var category := "tractor"
var items: Array[Dictionary] = []
var selected_index := 0
var item_scroll: ScrollContainer
var item_grid: GridContainer
var title_label: Label
var money_label: Label
var status_label: Label
var detail_name: Label
var detail_status: Label
var detail_params: Label
var trailer_check_label: Label
var detail_preview
var category_tractor: Button
var category_trailer: Button
var category_alcohol: Button
var touch_up: Button
var touch_down: Button
var touch_activate: Button
var touch_sell: Button
var touch_close: Button
var trailer_checks: Array[CheckBox] = []
var up_was_down := false
var down_was_down := false
var enter_was_down := false
var toggle_was_down := false
var sell_was_down := false


func configure(game_node) -> void:
	game = game_node


func _ready() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.012, 0.017, 0.012, 0.96)
	add_child(shade)

	var panel := ColorRect.new()
	panel.position = Vector2(22.0, 18.0)
	panel.size = Vector2(1236.0, 684.0)
	panel.color = Color("#172017")
	add_child(panel)

	title_label = _label(Vector2(40, 28), Vector2(760, 42), 28, Color("#f0d477"))
	money_label = _label(Vector2(805, 30), Vector2(420, 38), 22, Color("#8ee67f"))
	money_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	category_tractor = _shop_button("CIĄGNIKI", Vector2(40, 76), Vector2(205, 44))
	category_trailer = _shop_button("PRZYCZEPY", Vector2(254, 76), Vector2(205, 44))
	category_alcohol = _shop_button("ALKOHOL", Vector2(468, 76), Vector2(205, 44))
	category_tractor.pressed.connect(func(): _set_category("tractor"))
	category_trailer.pressed.connect(func(): _set_category("trailer"))
	category_alcohol.pressed.connect(func(): _set_category("alcohol"))

	item_scroll = ScrollContainer.new()
	item_scroll.position = Vector2(40, 132)
	item_scroll.size = Vector2(724, 482)
	item_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(item_scroll)
	item_grid = GridContainer.new()
	item_grid.columns = 2
	item_grid.custom_minimum_size = Vector2(700, 0)
	item_grid.add_theme_constant_override("h_separation", 8)
	item_grid.add_theme_constant_override("v_separation", 8)
	item_scroll.add_child(item_grid)

	var details_back := ColorRect.new()
	details_back.position = Vector2(784, 76)
	details_back.size = Vector2(452, 538)
	details_back.color = Color(0.035, 0.052, 0.035, 0.96)
	add_child(details_back)
	detail_name = _label(Vector2(800, 86), Vector2(420, 32), 21, Color("#f0d477"))
	detail_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail_preview = PreviewScript.new()
	detail_preview.position = Vector2(806, 124)
	detail_preview.size = Vector2(408, 220)
	add_child(detail_preview)
	detail_status = _label(Vector2(802, 350), Vector2(416, 30), 16, Color("#8ee67f"))
	detail_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail_params = _label(Vector2(806, 382), Vector2(408, 112), 16, Color.WHITE)
	detail_params.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_params.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	trailer_check_label = _label(Vector2(802, 490), Vector2(416, 26), 14, Color("#d6c98d"))
	trailer_check_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for copy_index in range(5):
		var checkbox := CheckBox.new()
		checkbox.position = Vector2(830 + copy_index * 73, 520)
		checkbox.size = Vector2(66, 44)
		checkbox.text = str(copy_index + 1)
		checkbox.add_theme_font_size_override("font_size", 15)
		UiStyleScript.apply_gray_checkbox(checkbox)
		var captured_index := copy_index
		checkbox.pressed.connect(func(): _toggle_trailer_copy(captured_index))
		add_child(checkbox)
		trailer_checks.append(checkbox)

	status_label = _label(Vector2(790, 568), Vector2(438, 44), 15, Color("#ead994"))
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	touch_up = _shop_button("▲", Vector2(40, 632), Vector2(66, 54))
	touch_down = _shop_button("▼", Vector2(114, 632), Vector2(66, 54))
	touch_activate = _shop_button("KUP / WYBIERZ", Vector2(790, 624), Vector2(190, 62))
	touch_sell = _shop_button("SPRZEDAJ", Vector2(990, 624), Vector2(120, 62))
	touch_close = _shop_button("ZAMKNIJ", Vector2(1120, 624), Vector2(108, 62))
	touch_up.pressed.connect(func(): _touch_move(-1))
	touch_down.pressed.connect(func(): _touch_move(1))
	touch_activate.pressed.connect(_activate_selected)
	touch_sell.pressed.connect(_sell_selected_tractor)
	touch_close.pressed.connect(close_shop)


func open_shop(roadside: bool) -> void:
	roadside_only = roadside
	category = "alcohol" if roadside else "tractor"
	selected_index = 0
	status_label.text = ""
	_build_items()
	visible = true
	_refresh()


func close_shop() -> void:
	visible = false


func _process(_delta: float) -> void:
	if not visible or items.is_empty():
		return
	var up_down := Input.is_key_pressed(KEY_UP)
	var down_down := Input.is_key_pressed(KEY_DOWN)
	var enter_down := Input.is_key_pressed(KEY_ENTER) or Input.is_key_pressed(KEY_KP_ENTER)
	var toggle_down := Input.is_key_pressed(KEY_T)
	var sell_down := Input.is_key_pressed(KEY_DELETE) or Input.is_key_pressed(KEY_S)
	if up_down and not up_was_down:
		_touch_move(-1)
	if down_down and not down_was_down:
		_touch_move(1)
	if enter_down and not enter_was_down:
		_activate_selected()
	if toggle_down and not toggle_was_down:
		_toggle_selected_trailer()
	if sell_down and not sell_was_down:
		_sell_selected_tractor()
	up_was_down = up_down
	down_was_down = down_down
	enter_was_down = enter_down
	toggle_was_down = toggle_down
	sell_was_down = sell_down


func _set_category(value: String) -> void:
	if roadside_only and value != "alcohol":
		return
	category = value
	selected_index = 0
	status_label.text = ""
	_build_items()
	_refresh()
	item_scroll.scroll_vertical = 0


func _build_items() -> void:
	items.clear()
	if category == "tractor":
		for model_name in Catalog.TRACTORS:
			items.append({"kind": "tractor", "id": String(model_name)})
	elif category == "trailer":
		for trailer_name in Catalog.TRAILERS:
			items.append({"kind": "trailer", "id": String(trailer_name)})
	else:
		for type in ["wine", "spirit_wine", "vodka", "moonshine", "spirit"]:
			items.append({"kind": "alcohol", "id": type})


func _refresh() -> void:
	title_label.text = (
		_tr("SKLEP Z ALKOHOLEM", "ALCOHOL SHOP")
		if roadside_only else _tr("SKLEP POJAZDÓW I PRZYCZEP", "VEHICLE AND TRAILER SHOP")
	)
	money_label.text = "%s: $%.2f" % [_tr("Pieniądze", "Money"), game.money_cents / 100.0]
	category_tractor.visible = not roadside_only
	category_trailer.visible = not roadside_only
	category_alcohol.visible = not roadside_only
	category_tractor.disabled = category == "tractor"
	category_trailer.disabled = category == "trailer"
	category_alcohol.disabled = category == "alcohol"
	category_tractor.text = _tr("CIĄGNIKI", "VEHICLES")
	category_trailer.text = _tr("PRZYCZEPY", "TRAILERS")
	category_alcohol.text = _tr("ALKOHOL", "ALCOHOL")

	for child in item_grid.get_children():
		item_grid.remove_child(child)
		child.queue_free()
	for index in range(items.size()):
		item_grid.add_child(_make_item_card(index))
	selected_index = clampi(selected_index, 0, maxi(0, items.size() - 1))
	_refresh_details()
	var row := int(selected_index / 2)
	item_scroll.set_deferred("scroll_vertical", maxi(0, row * 116 - 116))


func _make_item_card(index: int) -> Button:
	var item := items[index]
	var kind := String(item.kind)
	var id := String(item.id)
	var data := _item_data(item)
	var card := Button.new()
	card.custom_minimum_size = Vector2(346, 106)
	card.text = ""
	var style := StyleBoxFlat.new()
	style.bg_color = _card_color(item, index == selected_index)
	style.border_color = Color("#d2b45d") if index == selected_index else Color("#4d5b45")
	style.set_border_width_all(2)
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	card.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate()
	hover.bg_color = style.bg_color.lightened(0.10)
	card.add_theme_stylebox_override("hover", hover)
	if DisplayServer.get_name() != "headless":
		var preview = PreviewScript.new()
		preview.position = Vector2(7, 7)
		preview.size = Vector2(132, 92)
		preview.configure(kind, id, data)
		card.add_child(preview)
	var name := Label.new()
	name.position = Vector2(147, 8)
	name.size = Vector2(190, 28)
	name.text = _display_name(item)
	name.add_theme_font_size_override("font_size", 16)
	name.add_theme_color_override("font_color", Color("#f0d477") if index == selected_index else Color.WHITE)
	name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(name)
	var summary := Label.new()
	summary.position = Vector2(147, 38)
	summary.size = Vector2(190, 27)
	summary.text = _card_summary(item)
	summary.add_theme_font_size_override("font_size", 13)
	summary.add_theme_color_override("font_color", Color("#bdc9ae"))
	summary.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(summary)
	var status := Label.new()
	status.position = Vector2(147, 69)
	status.size = Vector2(190, 25)
	status.text = _card_status(item)
	status.add_theme_font_size_override("font_size", 13)
	status.add_theme_color_override("font_color", Color("#8ee67f"))
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(status)
	var captured_index := index
	card.pressed.connect(func():
		selected_index = captured_index
		status_label.text = ""
		_refresh()
	)
	return card


func _refresh_details() -> void:
	if items.is_empty():
		return
	var item := items[selected_index]
	var kind := String(item.kind)
	var id := String(item.id)
	var data := _item_data(item)
	var demo_locked: bool = game.is_catalog_item_demo_locked(kind, id)
	detail_name.text = _display_name(item)
	if DisplayServer.get_name() != "headless":
		detail_preview.configure(kind, id, data)
	for checkbox in trailer_checks:
		checkbox.visible = false
	trailer_check_label.visible = false
	touch_sell.visible = false
	touch_activate.disabled = false
	if kind == "tractor":
		var owned: bool = game.purchased_tractors.has(id)
		var selected_vehicle: bool = game.current_vehicle_name == id
		var trips := int(game.tractor_trip_counts.get(id, 0))
		var resale := _tractor_resale(id)
		detail_status.text = (
			_tr("DEMO — KUP PEŁNĄ WERSJĘ GRY", "DEMO — BUY THE FULL GAME")
			if demo_locked else (
				_tr("UŻYWANY", "IN USE") if selected_vehicle
				else (_tr("POSIADASZ", "OWNED") if owned else _tr("NIEPOSIADANY", "NOT OWNED"))
			)
		)
		detail_params.text = _tr(
			"Prędkość maks.: %.0f km/h\nMoc: %.0f KM\nUciąg znamionowy: %.1f t\nPrzejazdy: %d | Cena: $%d",
			"Top speed: %.0f km/h\nPower: %.0f HP\nRated pull: %.1f t\nTrips: %d | Price: $%d"
		) % [
			float(data.max_speed), float(data.horsepower),
			9.0 * float(data.horsepower) / 300.0, trips, int(data.price)
		]
		touch_activate.text = (
			_tr("KUP PEŁNĄ GRĘ", "BUY FULL GAME")
			if demo_locked else (
				_tr("UŻYWANY", "IN USE") if selected_vehicle
				else (_tr("WYBIERZ", "SELECT") if owned else _tr("KUP $%d", "BUY $%d") % int(data.price))
			)
		)
		touch_activate.disabled = selected_vehicle and not demo_locked
		touch_sell.visible = owned and int(data.price) > 0 and not demo_locked
		touch_sell.text = _tr("SPRZEDAJ\n$%d", "SELL\n$%d") % resale
	elif kind == "trailer":
		var owned_count := int(game.purchased_trailer_counts.get(id, 0))
		var active_count: int = game.active_trailer_names.count(id)
		detail_status.text = (
			_tr("DEMO — KUP PEŁNĄ WERSJĘ GRY", "DEMO — BUY THE FULL GAME")
			if demo_locked else _tr(
				"POSIADASZ: %d/5 | PODŁĄCZONE: %d/3",
				"OWNED: %d/5 | CONNECTED: %d/3"
			) % [owned_count, active_count]
		)
		detail_params.text = _tr(
			"Ładowność: %.1f t\nMnożnik premii: x%.1f\nCena jednej sztuki: $%d\nZaznacz ptaszkiem przyczepy używane w zestawie.",
			"Capacity: %.1f t\nBonus multiplier: x%.1f\nPrice per unit: $%d\nTick the trailers used in the set."
		) % [float(data.capacity), float(data.mass_multiplier), int(data.price)]
		trailer_check_label.visible = true
		trailer_check_label.text = _tr(
			"PODŁĄCZONE SZTUKI — MAKSYMALNIE 3 ŁĄCZNIE",
			"CONNECTED COPIES — MAXIMUM 3 TOTAL"
		)
		for copy_index in range(trailer_checks.size()):
			var checkbox := trailer_checks[copy_index]
			checkbox.visible = true
			checkbox.disabled = demo_locked or copy_index >= owned_count
			checkbox.set_pressed_no_signal(copy_index < active_count)
		touch_activate.text = (
			_tr("KUP PEŁNĄ GRĘ", "BUY FULL GAME")
			if demo_locked else (
				_tr("MASZ JUŻ 5", "ALREADY OWN 5")
				if owned_count >= 5 else _tr("KUP KOLEJNĄ\n$%d", "BUY ANOTHER\n$%d") % int(data.price)
			)
		)
		touch_activate.disabled = owned_count >= 5 and not demo_locked
	else:
		var owned_alcohol := int(game.alcohol.inventory.get(id, 0))
		detail_status.text = _tr("ZAPAS: %d", "STOCK: %d") % owned_alcohol
		detail_params.text = _alcohol_description(id)
		touch_activate.text = _tr("KUP\n$%.2f", "BUY\n$%.2f") % (int(data.price) / 100.0)
	touch_close.text = _tr("ZAMKNIJ", "CLOSE")
	touch_up.text = "▲"
	touch_down.text = "▼"


func _activate_selected() -> void:
	if items.is_empty():
		return
	var item := items[selected_index]
	var kind := String(item.kind)
	var id := String(item.id)
	if game.is_catalog_item_demo_locked(kind, id):
		status_label.text = _tr("KUP PEŁNĄ WERSJĘ GRY", "BUY THE FULL GAME")
		_refresh()
		return
	if kind == "alcohol":
		var result: Dictionary = game.alcohol.buy(id, game.money_cents)
		game.money_cents = int(result.money)
		status_label.text = (
			_tr("KUPIONO: %s", "BOUGHT: %s") % _display_name(item)
			if bool(result.ok) else _tr("BRAK PIENIĘDZY", "NOT ENOUGH MONEY")
		)
		if bool(result.ok) and roadside_only and game.roadside_npcs != null:
			game.roadside_npcs.play_purchase_animation(
				game.tractor_x if game.player_in_tractor else game.farmer_x
			)
	elif kind == "tractor":
		var data: Dictionary = Catalog.tractor(id)
		if game.purchased_tractors.has(id):
			game.switch_vehicle_model(id)
			status_label.text = _tr("WYBRANO: %s", "SELECTED: %s") % id
		elif game.money_cents >= int(data.price) * 100:
			game.money_cents -= int(data.price) * 100
			game.purchased_tractors[id] = true
			game.switch_vehicle_model(id)
			status_label.text = _tr("KUPIONO: %s", "BOUGHT: %s") % id
		else:
			status_label.text = _tr(
				"BRAK PIENIĘDZY — POTRZEBA $%d",
				"NOT ENOUGH MONEY — NEED $%d"
			) % int(data.price)
	else:
		var data: Dictionary = Catalog.trailer(id)
		var count := int(game.purchased_trailer_counts.get(id, 0))
		if count >= 5:
			status_label.text = _tr(
				"MASZ JUŻ 5 SZTUK — UŻYJ PTASZKÓW",
				"YOU OWN 5 — USE THE CHECKBOXES"
			)
		elif game.money_cents >= int(data.price) * 100:
			game.money_cents -= int(data.price) * 100
			game.purchased_trailer_counts[id] = count + 1
			status_label.text = _tr(
				"KUPIONO PRZYCZEPĘ: %s — SZTUK: %d",
				"TRAILER BOUGHT: %s — OWNED: %d"
			) % [id, count + 1]
		else:
			status_label.text = _tr(
				"BRAK PIENIĘDZY — POTRZEBA $%d",
				"NOT ENOUGH MONEY — NEED $%d"
			) % int(data.price)
	_refresh()


func _toggle_selected_trailer() -> void:
	if items.is_empty() or String(items[selected_index].kind) != "trailer":
		return
	var id := String(items[selected_index].id)
	var owned_count := int(game.purchased_trailer_counts.get(id, 0))
	var active_count: int = game.active_trailer_names.count(id)
	if owned_count <= 0:
		status_label.text = _tr("NAJPIERW KUP PRZYCZEPĘ", "BUY THE TRAILER FIRST")
		_refresh()
		return
	_toggle_trailer_copy(active_count if active_count < owned_count else active_count - 1)


func _toggle_trailer_copy(copy_index: int) -> void:
	if items.is_empty() or String(items[selected_index].kind) != "trailer":
		return
	var id := String(items[selected_index].id)
	if game.is_catalog_item_demo_locked("trailer", id):
		status_label.text = _tr("KUP PEŁNĄ WERSJĘ GRY", "BUY THE FULL GAME")
		_refresh()
		return
	var owned_count := int(game.purchased_trailer_counts.get(id, 0))
	if copy_index < 0 or copy_index >= owned_count:
		_refresh()
		return
	if game._loaded_cargo_tons() > 0.01 or not String(game.cargo_action).is_empty():
		status_label.text = _tr(
			"ROZŁADUJ PRZYCZEPY PRZED ZMIANĄ ZESTAWU",
			"UNLOAD TRAILERS BEFORE CHANGING THE SET"
		)
		_refresh()
		return
	if game.trailers.size() - game._attached_trailer_count() > 0:
		status_label.text = _tr(
			"NAJPIERW ZBIERZ ODCZEPIĘTE PRZYCZEPY [O]",
			"REATTACH PARKED TRAILERS FIRST [O]"
		)
		_refresh()
		return
	var active_count: int = game.active_trailer_names.count(id)
	if copy_index < active_count:
		for index in range(game.active_trailer_names.size() - 1, -1, -1):
			if game.active_trailer_names[index] == id:
				game.active_trailer_names.remove_at(index)
				break
	elif game.active_trailer_names.size() >= 3:
		status_label.text = _tr(
			"MAKSYMALNIE 3 AKTYWNE PRZYCZEPY",
			"MAXIMUM 3 ACTIVE TRAILERS"
		)
		_refresh()
		return
	else:
		game.active_trailer_names.append(id)
	if game.current_vehicle_name in ["Fiat 126p", "Autosan H9-21"]:
		game.road_trailer_attachment_explicit = not game.active_trailer_names.is_empty()
	game.rebuild_active_trailers()
	status_label.text = _tr(
		"AKTYWNE PRZYCZEPY: %d/3",
		"ACTIVE TRAILERS: %d/3"
	) % game.active_trailer_names.size()
	_refresh()


func _sell_selected_tractor() -> void:
	if roadside_only or items.is_empty():
		return
	var item := items[selected_index]
	if String(item.kind) != "tractor":
		return
	var id := String(item.id)
	if game.is_catalog_item_demo_locked("tractor", id):
		status_label.text = _tr("KUP PEŁNĄ WERSJĘ GRY", "BUY THE FULL GAME")
		return
	if not game.purchased_tractors.has(id):
		status_label.text = _tr("NAJPIERW KUP TEN POJAZD", "BUY THIS VEHICLE FIRST")
		return
	var data: Dictionary = Catalog.tractor(id)
	if int(data.price) <= 0:
		status_label.text = _tr("TEGO POJAZDU NIE MOŻNA SPRZEDAĆ", "THIS VEHICLE CANNOT BE SOLD")
		return
	if game.purchased_tractors.size() <= 1:
		status_label.text = _tr(
			"NIE MOŻNA SPRZEDAĆ OSTATNIEGO POJAZDU",
			"YOU CANNOT SELL YOUR LAST VEHICLE"
		)
		return
	if game.current_vehicle_name == id and (
		game._loaded_cargo_tons() > 0.01 or not String(game.cargo_action).is_empty()
	):
		status_label.text = _tr("NAJPIERW ROZŁADUJ PRZYCZEPY", "UNLOAD THE TRAILERS FIRST")
		return
	var resale := _tractor_resale(id)
	game.money_cents += resale * 100
	game.purchased_tractors.erase(id)
	game.tractor_trip_counts.erase(id)
	if game.current_vehicle_name == id:
		game.switch_vehicle_model(String(game.purchased_tractors.keys()[0]))
	status_label.text = _tr("SPRZEDANO ZA $%d", "SOLD FOR $%d") % resale
	_refresh()


func _tractor_resale(id: String) -> int:
	var data: Dictionary = Catalog.tractor(id)
	var trips := int(game.tractor_trip_counts.get(id, 0))
	var value_ratio := maxf(0.30, 1.0 - trips * 0.10)
	return int(round(int(data.price) * value_ratio))


func _item_data(item: Dictionary) -> Dictionary:
	var kind := String(item.kind)
	var id := String(item.id)
	if kind == "tractor":
		return Catalog.tractor(id)
	if kind == "trailer":
		return Catalog.trailer(id)
	return Dictionary(Alcohol.TYPES[id]).duplicate(true)


func _display_name(item: Dictionary) -> String:
	var kind := String(item.kind)
	var id := String(item.id)
	if kind == "alcohol":
		return String(Alcohol.TYPES[id].name) if game.language == "PL" else String(ALCOHOL_EN[id])
	return id


func _card_summary(item: Dictionary) -> String:
	var kind := String(item.kind)
	var data := _item_data(item)
	if kind == "tractor":
		return "%.0f km/h | %.0f %s" % [
			float(data.max_speed), float(data.horsepower), _tr("KM", "HP")
		]
	if kind == "trailer":
		return "%.1f t | x%.1f" % [float(data.capacity), float(data.mass_multiplier)]
	return "$%.2f | %s" % [
		int(data.price) / 100.0,
		_tr("zapas %d", "stock %d") % int(game.alcohol.inventory.get(String(item.id), 0))
	]


func _card_status(item: Dictionary) -> String:
	var kind := String(item.kind)
	var id := String(item.id)
	if kind == "tractor":
		if game.is_catalog_item_demo_locked(kind, id):
			return _tr("DEMO — ZABLOKOWANY", "DEMO — LOCKED")
		if game.current_vehicle_name == id:
			return "✓ " + _tr("UŻYWANY", "IN USE")
		if game.purchased_tractors.has(id):
			return "✓ " + _tr("POSIADASZ", "OWNED")
		return "$%d" % int(Catalog.tractor(id).price)
	if kind == "trailer":
		if game.is_catalog_item_demo_locked(kind, id):
			return _tr("DEMO — ZABLOKOWANA", "DEMO — LOCKED")
		return "✓ %d/%d | $%d" % [
			game.active_trailer_names.count(id),
			int(game.purchased_trailer_counts.get(id, 0)),
			int(Catalog.trailer(id).price)
		]
	return _tr("KUP", "BUY")


func _card_color(item: Dictionary, selected_card: bool) -> Color:
	if selected_card:
		return Color("#315334")
	var kind := String(item.kind)
	var id := String(item.id)
	if kind == "tractor" and game.purchased_tractors.has(id):
		return Color("#273d29")
	if kind == "trailer" and game.active_trailer_names.count(id) > 0:
		return Color("#273d29")
	return Color("#202820")


func _alcohol_description(id: String) -> String:
	var descriptions_pl := {
		"wine": "Zwykłe wino: szybkie uzupełnienie NapitY i krótki boost silnika x2.",
		"spirit_wine": "Efekt trzech win, +10 KM na przejazd i wolniejszy spadek NapitY.",
		"vodka": "+30 KM na przejazd, stabilny chód i pięć sekund boostu x3.",
		"moonshine": "Dziesięć sekund boostu x3, NapitY spada trzy razy wolniej.",
		"spirit": "Butelka daje cztery szklanki; boost x3,5 i najwolniejszy spadek NapitY."
	}
	var descriptions_en := {
		"wine": "Regular wine: restores Drunk and gives a short x2 engine boost.",
		"spirit_wine": "Three-wine effect, +10 HP for the trip and slower Drunk decay.",
		"vodka": "+30 HP for the trip, stable walking and a five-second x3 boost.",
		"moonshine": "Ten-second x3 boost; Drunk decays three times slower.",
		"spirit": "One bottle gives four glasses; x3.5 boost and the slowest Drunk decay."
	}
	return String((descriptions_pl if game.language == "PL" else descriptions_en).get(id, ""))


func _label(at: Vector2, label_size: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = at
	label.size = label_size
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	add_child(label)
	return label


func _shop_button(text_value: String, position_value: Vector2, size_value: Vector2) -> Button:
	var button := Button.new()
	button.text = text_value
	button.position = position_value
	button.size = size_value
	button.add_theme_font_size_override("font_size", 15)
	add_child(button)
	return button


func _touch_move(direction: int) -> void:
	if items.is_empty():
		return
	selected_index = posmod(selected_index + direction, items.size())
	status_label.text = ""
	_refresh()


func _tr(polish: String, english: String) -> String:
	return polish if game == null or game.language == "PL" else english
