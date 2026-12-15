extends Control

const CARD_SCENE = preload("res://scenes/Card.tscn")
const RELIC_ICON_SCENE = preload("res://scenes/Relic.tscn")
const PAUSE_MENU_SCENE = preload("res://scenes/PauseMenu.tscn")

var shop_offers: Array = []
var selected_card_data: Dictionary = {}
var selected_card_ui: Control = null

func _ready() -> void:
	update_ui()
	generate_shop_stock()
		
	if has_node("DeckButton"):
		$DeckButton.pressed.connect(toggle_player_deck_view)
	if has_node("DeckPile"):
		$DeckPile.visible = false
		
	if has_node("NextLevelButton"):
		$NextLevelButton.pressed.connect(_on_next_level_pressed)
	
	$DeckPile/CloseButton.pressed.connect(func():
		$DeckPile.visible = false
		set_relics_interactive(true)
	)
	refresh_relics_display()


func update_ui() -> void:
	if has_node("BalanceLabel"):
		$BalanceLabel.text = "Nectar: " + str(GameManager.balance)
	if has_node("LevelLabel"):
		$LevelLabel.text = "Level: " + str(GameManager.current_level)
	if has_node("DeckButton/CardAmount"):
		$DeckButton/CardAmount.text = str(GameManager.player_deck.size())


func _is_card_already_offered(card_name: String) -> bool:
	for existing in shop_offers:
		if existing.get("name", "") == card_name:
			return true
	return false

func _pick_from_pool(pool: Array, target_total: int) -> void:
	for card in pool:
		if shop_offers.size() >= target_total:
			break
		var c_name: String = card.get("name", "")
		if c_name == "" or _is_card_already_offered(c_name):
			continue
		shop_offers.append(card)

func generate_shop_stock() -> void:
	shop_offers.clear()

	if not GameManager.saved_shop_offers.is_empty():
		for entry in GameManager.saved_shop_offers:
			var parts = str(entry).split(":", false, 1)
			if parts.size() != 2:
				continue
			var kind = parts[0]
			var item_id = parts[1]
			if _is_offer_duplicate(kind, item_id):
				continue
			if kind == "card":
				for card_data in GameManager.all_cards:
					if card_data["name"] == item_id:
						shop_offers.append({"kind": "card", "id": item_id, "cost": get_card_cost(item_id), "data": card_data})
						break
			elif kind == "bee":
				var bee = GameManager.get_bee(item_id)
				if bee and item_id not in GameManager.player_relics:
					shop_offers.append({"kind": "bee", "id": item_id, "cost": bee.price, "data": bee})
		display_shop_offers()
		return

	var pool_1: Array = []
	var pool_2: Array = []
	var pool_3: Array = []
	for card in GameManager.all_cards:
		var c_name = card["name"]
		if c_name in GameManager.player_deck:
			continue
		if c_name.ends_with("1"): pool_1.append(card)
		elif c_name.ends_with("2"): pool_2.append(card)
		elif c_name.ends_with("3"): pool_3.append(card)

	pool_1.shuffle()
	pool_2.shuffle()
	pool_3.shuffle()

	_append_card_pool(pool_3, 2)
	_append_card_pool(pool_2, 5)
	_append_card_pool(pool_1, 10)

	var bee_pool: Array[BeeData] = []
	for bee_id in GameManager.all_bees.keys():
		if bee_id not in GameManager.player_relics:
			bee_pool.append(GameManager.all_bees[bee_id])
	bee_pool.shuffle()

	var bee_limit = shop_offers.size() + 2
	for bee in bee_pool:
		if shop_offers.size() >= bee_limit:
			break
		if not _is_offer_duplicate("bee", bee.id):
			shop_offers.append({"kind": "bee", "id": bee.id, "cost": bee.price, "data": bee})

	_sync_saved_shop_offers()
	GameManager.current_scene_state = "shop"
	GameManager.save_game()
	display_shop_offers()

func _is_offer_duplicate(kind: String, item_id: String) -> bool:
	for offer in shop_offers:
		if offer["kind"] == kind and offer["id"] == item_id:
			return true
	return false

func _append_card_pool(pool: Array, target_size: int) -> void:
	for card in pool:
		if shop_offers.size() >= target_size:
			break
		var c_name = card["name"]
		if not _is_offer_duplicate("card", c_name):
			shop_offers.append({"kind": "card", "id": c_name, "cost": get_card_cost(c_name), "data": card})

func _sync_saved_shop_offers() -> void:
	GameManager.saved_shop_offers.clear()
	for offer in shop_offers:
		GameManager.saved_shop_offers.append(offer["kind"] + ":" + offer["id"])


func get_card_cost(card_name: String) -> int:
	if card_name.ends_with("1"):
		return 200
	elif card_name.ends_with("2"):
		return 250
	elif card_name.ends_with("3"):
		return 300
	return 200

func display_shop_offers() -> void:
	var container = $CardsOffered if has_node("CardsOffered") else self
	
	for child in container.get_children():
		if child.has_meta("card_data") or child.has_meta("is_placeholder"):
			child.queue_free()
			
	for card_data in shop_offers:
		var card_ui = CARD_SCENE.instantiate()
		container.add_child(card_ui)
		
		var cost = get_card_cost(card_data["name"])
		card_ui.set_card(card_data["name"], card_data["value"], card_data.get("texture", null), cost)
		card_ui.set_meta("card_data", card_data)
		
		card_ui.card_selected.connect(func(clicked_card): handle_offer_click(card_data, card_ui))

func handle_offer_click(offer: Dictionary, ui_node: Control) -> void:
	if selected_card_ui != ui_node:
		if selected_card_ui and is_instance_valid(selected_card_ui):
			selected_card_ui.set_highlighted(false)
			
		selected_card_data = offer
		selected_card_ui = ui_node
		ui_node.set_highlighted(true)
		
		if has_node("Info"):
			$Info.text = "Zaznaczono ofertę. Kliknij ponownie, aby kupić."
		return

	var cost: int = offer["cost"]
	if GameManager.balance >= cost:
		GameManager.balance -= cost
		
		match offer["kind"]:
			"card":
				GameManager.player_deck.append(offer["id"])
				refresh_player_deck_display()
			"bee":
				GameManager.player_relics.append(offer["id"])
				refresh_relics_display()
		
		shop_offers.erase(offer)
		_sync_saved_shop_offers()
		GameManager.save_game()
		
		var placeholder = Control.new()
		placeholder.custom_minimum_size = ui_node.custom_minimum_size
		placeholder.set_meta("is_placeholder", true)
		
		var parent = ui_node.get_parent()
		var idx = ui_node.get_index()
		parent.add_child(placeholder)
		parent.move_child(placeholder, idx)
		ui_node.queue_free()
		
		selected_card_data = {}
		selected_card_ui = null
		update_ui()
		
		if has_node("Info"):
			$Info.text = "Kupiono za $" + str(cost) + "!"
	else:
		if has_node("Info"):
			$Info.text = "Za mało złota! (Potrzeba: $" + str(cost) + ")"


func toggle_player_deck_view() -> void:
	if has_node("DeckPile"):
		var is_visible = not $DeckPile.visible
		$DeckPile.visible = is_visible
		set_relics_interactive(not is_visible)
		
		if is_visible:
			refresh_player_deck_display()

func refresh_player_deck_display() -> void:
	if not has_node("DeckPile"):
		return
		
	var container = $DeckPile/ScrollContainer/DeckPile2 if has_node("DeckPile/ScrollContainer/DeckPile2") else $DeckPile
	
	for child in container.get_children():
		if child.has_meta("card_data") or child.has_method("set_card"):
			child.queue_free()
		
	for card_name in GameManager.player_deck:
		for card_data in GameManager.all_cards:
			if card_data["name"] == card_name:
				var card_preview = CARD_SCENE.instantiate()
				container.add_child(card_preview)
				card_preview.set_card(card_data["name"], card_data["value"], card_data.get("texture", null))
				card_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
				break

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
		
	var filter_mode = Control.MOUSE_FILTER_STOP if is_active else Control.MOUSE_FILTER_IGNORE
	for relic in $RelicContainer.get_children():
		relic.mouse_filter = filter_mode

func _on_next_level_pressed() -> void:
	GameManager.current_level += 1
	GameManager.balance += GameManager.get_round_start_gold_bonus()
	
	# save
	GameManager.current_scene_state = "main"
	GameManager.save_game()
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if $DeckPile.visible:
			$DeckPile.visible = false
			set_relics_interactive(true)
			get_viewport().set_input_as_handled()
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
