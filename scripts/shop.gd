
extends Control

const CARD_SCENE = preload("res://scenes/Card.tscn")
const RELIC_ICON_SCENE = preload("res://scenes/Relic.tscn")
const PAUSE_MENU_SCENE = preload("res://scenes/PauseMenu.tscn")

var shop_offers: Array[Dictionary] = []
var selected_offer: Dictionary = {}
var selected_offer_ui: Control = null


func _ready() -> void:
	_connect_signals()
	generate_shop_stock()
	update_ui()
	refresh_relics_display()


func _connect_signals() -> void:
	if has_node("DeckButton"):
		$DeckButton.pressed.connect(toggle_player_deck_view)

	if has_node("NextLevelButton"):
		$NextLevelButton.pressed.connect(_on_next_level_pressed)

	if has_node("DeckPile/CloseButton"):
		$DeckPile/CloseButton.pressed.connect(
			func():
				$DeckPile.visible = false
				set_relics_interactive(true)
		)

	if has_node("DeckPile"):
		$DeckPile.visible = false


func update_ui() -> void:
	if has_node("BalanceLabel"):
		$BalanceLabel.text = "Nectar: " + str(GameManager.balance)

	if has_node("LevelLabel"):
		$LevelLabel.text = "Level: " + str(GameManager.current_level)

	if has_node("DeckButton/CardAmount"):
		$DeckButton/CardAmount.text = str(GameManager.player_deck.size())


func generate_shop_stock() -> void:
	shop_offers.clear()

	if not GameManager.saved_shop_offers.is_empty():
		_restore_saved_offers()
		display_shop_offers()
		return

	var pool_1: Array[Dictionary] = []
	var pool_2: Array[Dictionary] = []
	var pool_3: Array[Dictionary] = []

	var seen_ids: Dictionary = {}

	for card_data in GameManager.all_cards:
		var card_id: String = str(card_data.get("name", ""))

		if card_id.is_empty():
			continue

		if seen_ids.has(card_id):
			continue

		seen_ids[card_id] = true

		if card_id in GameManager.player_deck:
			continue

		if card_id.ends_with("1"):
			pool_1.append(card_data)
		elif card_id.ends_with("2"):
			pool_2.append(card_data)
		elif card_id.ends_with("3"):
			pool_3.append(card_data)

	pool_1.shuffle()
	pool_2.shuffle()
	pool_3.shuffle()

	_append_card_pool(pool_3, 5)
	_append_card_pool(pool_2, 10)
	_append_card_pool(pool_1, 15)

	_generate_bee_offers(5)

	_sync_saved_shop_offers()
	GameManager.current_scene_state = "shop"
	GameManager.save_game()

	display_shop_offers()


func _restore_saved_offers() -> void:
	for entry in GameManager.saved_shop_offers:
		var parts := str(entry).split(":", false, 1)

		if parts.size() != 2:
			continue

		var kind: String = parts[0]
		var item_id: String = parts[1]

		if _is_offer_duplicate(kind, item_id):
			continue

		if kind == "card":
			var card_data := GameManager.get_card(item_id)

			if card_data.is_empty():
				continue

			if item_id in GameManager.player_deck:
				continue

			shop_offers.append({
				"kind": "card",
				"id": item_id,
				"cost": get_card_cost(item_id),
				"data": card_data
			})

		elif kind == "bee":
			var bee: BeeData = GameManager.get_bee(item_id)

			if bee == null:
				continue

			if item_id in GameManager.player_relics:
				continue

			shop_offers.append({
				"kind": "bee",
				"id": item_id,
				"cost": bee.price,
				"data": bee
			})


func _append_card_pool(pool: Array[Dictionary], target_total: int) -> void:
	for card_data in pool:
		if shop_offers.size() >= target_total:
			break

		var card_id: String = str(card_data.get("name", ""))

		if card_id.is_empty():
			continue

		if _is_offer_duplicate("card", card_id):
			continue

		shop_offers.append({
			"kind": "card",
			"id": card_id,
			"cost": get_card_cost(card_id),
			"data": card_data
		})


func _generate_bee_offers(max_bees: int) -> void:
	var bee_pool: Array[BeeData] = []

	for bee_id in GameManager.all_bees.keys():
		if bee_id in GameManager.player_relics:
			continue

		var bee: BeeData = GameManager.get_bee(bee_id)

		if bee != null:
			bee_pool.append(bee)

	bee_pool.shuffle()

	var added := 0

	for bee in bee_pool:
		if added >= max_bees:
			break

		if _is_offer_duplicate("bee", bee.id):
			continue

		shop_offers.append({
			"kind": "bee",
			"id": bee.id,
			"cost": bee.price,
			"data": bee
		})

		added += 1


func _is_offer_duplicate(kind: String, item_id: String) -> bool:
	for offer in shop_offers:
		if offer.get("kind") == kind and offer.get("id") == item_id:
			return true

	return false


func _sync_saved_shop_offers() -> void:
	GameManager.saved_shop_offers.clear()

	for offer in shop_offers:
		GameManager.saved_shop_offers.append(
			str(offer["kind"]) + ":" + str(offer["id"])
		)


func get_card_cost(card_id: String) -> int:
	if card_id.ends_with("1"):
		return 200

	if card_id.ends_with("2"):
		return 250

	if card_id.ends_with("3"):
		return 300

	return 200


func display_shop_offers() -> void:
	var container = $CardsOffered
	_clear_offer_display(container)

	for offer in shop_offers:
		var card_ui = CARD_SCENE.instantiate()
		container.add_child(card_ui)

		var item_name := ""
		var item_value := 0
		var item_texture: Texture2D = null

		if offer["kind"] == "card":
			var card_data: Dictionary = offer["data"]

			item_name = str(card_data["name"])
			item_value = int(card_data["value"])
			item_texture = card_data.get("texture")

		elif offer["kind"] == "bee":
			var bee: BeeData = offer["data"]

			item_name = bee.bee_name
			item_value = 0
			item_texture = bee.icon

			card_ui.tooltip_text = bee.description

		card_ui.set_card(
			item_name,
			item_value,
			item_texture,
			int(offer["cost"])
		)

		card_ui.set_meta("shop_offer", offer)
		card_ui.card_selected.connect(
			_on_offer_card_selected.bind(offer, card_ui)
		)


func _clear_offer_display(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _on_offer_card_selected(
	_clicked_card: Control,
	offer: Dictionary,
	ui_node: Control
) -> void:
	handle_offer_click(offer, ui_node)


func handle_offer_click(offer: Dictionary, ui_node: Control) -> void:
	if selected_offer_ui != ui_node:
		_clear_selection()

		selected_offer = offer
		selected_offer_ui = ui_node
		ui_node.set_highlighted(true)

		if has_node("Info"):
			$Info.text = "Zaznaczono ofertę. Kliknij ponownie, aby kupić."

		return

	_buy_offer(offer, ui_node)


func _buy_offer(offer: Dictionary, ui_node: Control) -> void:
	var cost: int = int(offer["cost"])

	if GameManager.balance < cost:
		if has_node("Info"):
			$Info.text = "Za mało nektaru. Potrzeba: " + str(cost)
		return

	var item_id: String = str(offer["id"])
	var kind: String = str(offer["kind"])

	if kind == "card" and item_id in GameManager.player_deck:
		_set_info("Ta karta jest już w talii.")
		return

	if kind == "bee" and item_id in GameManager.player_relics:
		_set_info("Ta pszczoła jest już odblokowana.")
		return

	GameManager.balance -= cost

	match kind:
		"card":
			GameManager.player_deck.append(item_id)
		"bee":
			GameManager.player_relics.append(item_id)
		_:
			GameManager.balance += cost
			_set_info("Nieznany typ oferty.")
			return

	shop_offers.erase(offer)
	_sync_saved_shop_offers()

	GameManager.save_game()

	_clear_selection()

	var parent := ui_node.get_parent()
	var index := ui_node.get_index()

	var placeholder := Control.new()
	placeholder.custom_minimum_size = ui_node.get_combined_minimum_size()
	placeholder.size_flags_horizontal = ui_node.size_flags_horizontal
	placeholder.size_flags_vertical = ui_node.size_flags_vertical
	placeholder.mouse_filter = Control.MOUSE_FILTER_IGNORE

	parent.add_child(placeholder)
	parent.move_child(placeholder, index)

	ui_node.queue_free()

	update_ui()
	refresh_relics_display()

	if has_node("DeckPile") and $DeckPile.visible:
		refresh_player_deck_display()

	_set_info("Zakupiono przedmiot za " + str(cost) + " nektaru.")


func _clear_selection() -> void:
	if selected_offer_ui != null and is_instance_valid(selected_offer_ui):
		selected_offer_ui.set_highlighted(false)

	selected_offer = {}
	selected_offer_ui = null


func _set_info(message: String) -> void:
	if has_node("Info"):
		$Info.text = message


func toggle_player_deck_view() -> void:
	if not has_node("DeckPile"):
		return

	$DeckPile.visible = not $DeckPile.visible
	set_relics_interactive(not $DeckPile.visible)

	if $DeckPile.visible:
		refresh_player_deck_display()


func refresh_player_deck_display() -> void:
	if not has_node("DeckPile/ScrollContainer/DeckPile2"):
		return

	var container = $DeckPile/ScrollContainer/DeckPile2
	_clear_preview_cards(container)

	for card_id in GameManager.player_deck:
		var card_data := GameManager.get_card(card_id)

		if card_data.is_empty():
			continue

		var preview = CARD_SCENE.instantiate()
		container.add_child(preview)

		preview.set_card(
			card_data["name"],
			card_data["value"],
			card_data.get("texture")
		)

		preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview.set_meta("card_data", card_data)


func _clear_preview_cards(container: Node) -> void:
	for child in container.get_children():
		if child.has_meta("card_data"):
			child.queue_free()


func refresh_relics_display() -> void:
	if not has_node("RelicContainer"):
		return

	var container = $RelicContainer

	for child in container.get_children():
		child.queue_free()

	for relic_id in GameManager.player_relics:
		var icon_node = RELIC_ICON_SCENE.instantiate()
		container.add_child(icon_node)
		icon_node.setup_from_id(relic_id)


func set_relics_interactive(is_active: bool) -> void:
	if not has_node("RelicContainer"):
		return

	var filter_mode := (
		Control.MOUSE_FILTER_STOP
		if is_active
		else Control.MOUSE_FILTER_IGNORE
	)

	for relic in $RelicContainer.get_children():
		relic.mouse_filter = filter_mode


func _on_next_level_pressed() -> void:
	GameManager.current_level += 1
	GameManager.balance += GameManager.get_round_start_gold_bonus()

	GameManager.current_scene_state = "main"
	GameManager.save_game()

	get_tree().change_scene_to_file("res://scenes/Main.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return

	if has_node("DeckPile") and $DeckPile.visible:
		$DeckPile.visible = false
		set_relics_interactive(true)
	else:
		toggle_pause()

	get_viewport().set_input_as_handled()


func toggle_pause() -> void:
	if get_tree().root.has_node("PauseMenu"):
		return

	var pause_instance = PAUSE_MENU_SCENE.instantiate()
	pause_instance.name = "PauseMenu"
	get_tree().root.add_child(pause_instance)
	get_tree().paused = true
