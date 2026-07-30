extends SceneTree


func _initialize() -> void:
	print("SHOP_TEST: start")
	var game = (load("res://main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	print("SHOP_TEST: instantiated")
	await process_frame
	print("SHOP_TEST: frame")
	game.main_menu.visible = false
	game.full_game_unlocked = false
	game.current_vehicle_name = "Ursus C-330"
	game.purchased_tractors.erase("Zetor 7245")
	game.shop_ui.open_shop(false)
	game.shop_ui._set_category("tractor")
	var locked_tractor_index := _find_item(game.shop_ui.items, "Zetor 7245")
	if locked_tractor_index < 0:
		_fail("Brakuje Zetora 7245 w sklepie demo.", game)
		return
	game.shop_ui.selected_index = locked_tractor_index
	game.shop_ui._refresh()
	var money_before: int = game.money_cents
	game.shop_ui._activate_selected()
	if (
		game.current_vehicle_name != "Ursus C-330"
		or game.purchased_tractors.has("Zetor 7245")
		or game.money_cents != money_before
		or "KUP PEŁNĄ" not in String(game.shop_ui.status_label.text)
	):
		_fail("Sklep pozwala kupić lub wybrać ciągnik od $2000 w demo.", game)
		return
	game.shop_ui._set_category("trailer")
	var locked_trailer_index := _find_item(game.shop_ui.items, "Sztywniara_3t")
	if locked_trailer_index < 0:
		_fail("Brakuje Sztywniary w sklepie demo.", game)
		return
	game.shop_ui.selected_index = locked_trailer_index
	game.shop_ui._refresh()
	var trailer_count_before := int(game.purchased_trailer_counts.get("Sztywniara_3t", 0))
	game.shop_ui._activate_selected()
	if (
		int(game.purchased_trailer_counts.get("Sztywniara_3t", 0)) != trailer_count_before
		or not game.shop_ui.trailer_checks[0].disabled
		or "KUP PEŁNĄ" not in String(game.shop_ui.status_label.text)
	):
		_fail("Sklep pozwala kupić lub podłączyć inną przyczepę w demo.", game)
		return
	game.shop_ui.close_shop()

	game.full_game_unlocked = true
	game.purchased_trailer_counts["Trzytonowka_3t"] = 2
	game.active_trailer_names.clear()
	game.active_trailer_names.append("Trzytonowka_3t")
	game.rebuild_active_trailers()
	game.shop_ui.open_shop(false)
	print("SHOP_TEST: opened")
	game.shop_ui._set_category("trailer")
	print("SHOP_TEST: trailers")
	game.shop_ui._toggle_trailer_copy(1)
	print("SHOP_TEST: toggle on")
	await process_frame
	await process_frame
	print("SHOP_TEST: toggle on frames")
	game.shop_ui._toggle_trailer_copy(1)
	print("SHOP_TEST: toggle off")
	await process_frame
	await process_frame
	print("SHOP_TEST: toggle off frames")
	game.shop_ui.close_shop()
	game.free()
	print("GODOT_SHOP_OK")
	quit(0)


func _find_item(items: Array, item_id: String) -> int:
	for index in range(items.size()):
		if String(items[index].id) == item_id:
			return index
	return -1


func _fail(message: String, game) -> void:
	push_error(message)
	game.free()
	quit(1)
