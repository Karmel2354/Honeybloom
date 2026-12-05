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

func generate_shop_stock() -> void:
	shop_offers.clear()
	
	# preventing save scumming to reset shop offfers
	if not GameManager.saved_shop_offers.is_empty():
		for saved_name in GameManager.saved_shop_offers:
			for card_data in GameManager.all_cards:
				if card_data["name"] == saved_name:
					shop_offers.append(card_data)
					break
		display_shop_offers()
		return
	
	var pool_1: Array = []
	var pool_2: Array = []
	var pool_3: Array = []
	
	for card in GameManager.all_cards:
		var c_name = card["name"]
		
		if c_name in GameManager.player_deck:
			continue
			
		if c_name.ends_with("1"):
			pool_1.append(card)
		elif c_name.ends_with("2"):
			pool_2.append(card)
		elif c_name.ends_with("3"):
			pool_3.append(card)
			
	pool_1.shuffle()
	pool_2.shuffle()
	pool_3.shuffle()
	
	# look for repeating cards
	for card in pool_3:
		if shop_offers.size() < 2 and card not in shop_offers:
			shop_offers.append(card)
		
	for card in pool_2:
		if shop_offers.size() < 2 + 3 and card not in shop_offers:
			shop_offers.append(card)
		
	for card in pool_1:
		if shop_offers.size() < 2 + 3 + 5 and card not in shop_offers:
			shop_offers.append(card)
	
	GameManager.saved_shop_offers.clear()
	for card_data in shop_offers:
		GameManager.saved_shop_offers.append(card_data["name"])
	
	GameManager.current_scene_state = "shop"
	GameManager.save_game()
	display_shop_offers()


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
		
		card_ui.card_selected.connect(func(clicked_card): handle_card_click(card_data, card_ui))

func handle_card_click(card_data: Dictionary, card_ui_node: Control) -> void:
	if selected_card_ui != card_ui_node:
		if selected_card_ui and is_instance_valid(selected_card_ui):
			selected_card_ui.set_highlighted(false)
			
		selected_card_data = card_data
		selected_card_ui = card_ui_node
		card_ui_node.set_highlighted(true)
		
		if has_node("Info"):
			$Info.text = "Zaznaczono kartę. Kliknij ponownie, aby kupić."
		return

	var cost = get_card_cost(card_data["name"])
	
	if GameManager.balance >= cost:
		GameManager.balance -= cost
		GameManager.player_deck.append(card_data["name"])
		
		shop_offers.erase(card_data)
		
		var placeholder = Control.new()
		placeholder.custom_minimum_size = card_ui_node.custom_minimum_size
		placeholder.set_meta("is_placeholder", true)
		
		var parent = card_ui_node.get_parent()
		var idx = card_ui_node.get_index()
		parent.add_child(placeholder)
		parent.move_child(placeholder, idx)
		card_ui_node.queue_free()
		
		selected_card_data = {}
		selected_card_ui = null
		
		update_ui()
		refresh_player_deck_display()
		
		if has_node("Info"):
			$Info.text = "Kupiono kartę za $" + str(cost) + "!"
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
		
	for relic_name in GameManager.player_relics:
		var icon_node = RELIC_ICON_SCENE.instantiate()
		container.add_child(icon_node)
		
		var tex = load("res://assets/bees/bee.jpg")
		icon_node.setup(relic_name, tex)
		
		if GameManager.ALL_BEES.has(relic_name):
			var bee_data = GameManager.ALL_BEES[relic_name]
			icon_node.tooltip_text = bee_data["name"] + "\n" + bee_data["desc"]

func set_relics_interactive(is_active: bool) -> void:
	if not has_node("RelicContainer"):
		return
		
	var filter_mode = Control.MOUSE_FILTER_STOP if is_active else Control.MOUSE_FILTER_IGNORE
	for relic in $RelicContainer.get_children():
		relic.mouse_filter = filter_mode

func _on_next_level_pressed() -> void:
	GameManager.current_level += 1
	if GameManager.current_round == 1 and GameManager.has_relic("bee_golden_coin"):
		GameManager.balance += 75
	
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
