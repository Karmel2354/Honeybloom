extends Control

const CARD_SCENE = preload("res://scenes/Card.tscn")

var shop_offers: Array = []
var selected_card_data: Dictionary = {}
var selected_card_ui: Control = null

func _ready() -> void:
	update_ui()
	generate_shop_stock()
	
	give_random_bee()
	
	if has_node("DeckButton"):
		$DeckButton.pressed.connect(toggle_player_deck_view)
	if has_node("DeckPile"):
		$DeckPile.visible = false
		
	if has_node("NextLevelButton"):
		$NextLevelButton.pressed.connect(_on_next_level_pressed)
	
	$DeckPile/CloseButton.pressed.connect(func(): $DeckPile.visible = false)


func update_ui() -> void:
	if has_node("BalanceLabel"):
		$BalanceLabel.text = "Nectar: " + str(GameManager.balance)
	if has_node("LevelLabel"):
		$LevelLabel.text = "Level: " + str(GameManager.current_level)
	if has_node("DeckButton/CardAmount"):
		$DeckButton/CardAmount.text = str(GameManager.player_deck.size())

func generate_shop_stock() -> void:
	shop_offers.clear()
	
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
	
	for i in range(min(2, pool_3.size())):
		shop_offers.append(pool_3[i])
		
	for i in range(min(3, pool_2.size())):
		shop_offers.append(pool_2[i])
		
	for i in range(min(5, pool_1.size())):
		shop_offers.append(pool_1[i])
	
	display_shop_offers()


func give_random_bee() -> void:
	var won_bee = GameManager.get_random_unlocked_bee()
	
	if won_bee != "":
		GameManager.player_relics.append(won_bee)
		GameManager.save_game()
		print("Zdobyto nową pszczołę: " + GameManager.ALL_BEES[won_bee]["name"])
	else:
		print("Gracz ma już odblokowane wszystkie pszczoły!")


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
		$DeckPile.visible = not $DeckPile.visible
		if $DeckPile.visible:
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

func _on_next_level_pressed() -> void:
	GameManager.current_level += 1
	if GameManager.current_round == 1 and GameManager.has_relic("bee_golden_coin"):
		GameManager.balance += 50
	
	# save
	GameManager.save_game()
	
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if has_node("DeckPile") and $DeckPile.visible:
			$DeckPile.visible = false
			get_viewport().set_input_as_handled()
		else:
			get_tree().quit()
