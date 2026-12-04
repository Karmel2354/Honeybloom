extends Control

const CARD_SCENE = preload("res://scenes/Card.tscn")
const RELIC_ICON_SCENE = preload("res://scenes/Relic.tscn")
const PAUSE_MENU_SCENE = preload("res://scenes/PauseMenu.tscn")

@export var master_sheets: Array[Texture2D]

const MAX_PLAYED_CARDS: int = 3
const MAX_HAND_CARDS: int = 5

const CARD_WIDTH = 696
const CARD_HEIGHT = 822
const SPACING_X = 6.7
const SPACING_Y = 5.6

var player_deck: Array = []
var deck: Array = []
var disc: Array = []
var hand_count: int = 0
var current_score: int = 0


func setup_card_textures() -> void:
	for card_data in GameManager.all_cards:
		var sheet_index = card_data.get("sheet", 0)
		if sheet_index >= master_sheets.size() or master_sheets[sheet_index] == null:
			continue
		
		var atlas_tex = AtlasTexture.new()
		atlas_tex.atlas = master_sheets[sheet_index]
		
		var x_pos = card_data["col"] * (CARD_WIDTH + SPACING_X)
		var y_pos = card_data["row"] * (CARD_HEIGHT + SPACING_Y)
		
		atlas_tex.region = Rect2(x_pos, y_pos, CARD_WIDTH, CARD_HEIGHT)
		card_data["texture"] = atlas_tex

func setup_player_deck() -> void:
	player_deck.clear()
	for card_name in GameManager.player_deck:
		for card_data in GameManager.all_cards:
			if card_data["name"] == card_name:
				player_deck.append(card_data.duplicate())
				break

func _ready():
	setup_card_textures()
	setup_player_deck()
	refresh_relics_display()

	$DrawButton.pressed.connect(toggle_draw_view)
	$DiscardButton.pressed.connect(toggle_discard_view)
	$NextTurnButton.pressed.connect(next_turn)

	update_draw_pile_count()
	$DrawPile.visible = false
	$DrawPile/CloseButton.pressed.connect(func(): $DrawPile.visible = false)
	$DiscardPile.visible = false
	$DiscardPile/CloseButton.pressed.connect(func(): $DiscardPile.visible = false)
	update_ui()
	
	start_level()


func start_level() -> void:
	disc.clear()
	deck = player_deck.duplicate(true)
	deck.shuffle()
	
	for child in $Hand.get_children():
		child.queue_free()
	for child in $PlayedCards.get_children():
		child.queue_free()
		
	hand_count = 0
	current_score = 0
	
	$NextTurnButton.text = "Next Turn"
	
	update_draw_pile_count()
	update_ui()
	draw()

func draw():
	if deck.is_empty():
		return

	var cards_to_draw = MAX_HAND_CARDS - hand_count

	for i in range(cards_to_draw):
		if deck.is_empty():
			break

		var card_data = deck.pop_back()
		var card = CARD_SCENE.instantiate()
		$Hand.add_child(card)

		card.set_meta("original_index", card.get_index())
		
		card.set_card(card_data["name"], card_data["value"], card_data.get("texture", null))
		card.set_meta("card_data", card_data)
		card.card_selected.connect(select_card)
		
		hand_count += 1

	update_draw_pile_count()
	refresh_draw_pile_display()
	
	if deck.is_empty():
		$NextTurnButton.text = "End Round"


func update_draw_pile_count():
	$DrawButton/CardAmount.text = str(deck.size())

func toggle_draw_view():
	$DrawPile.visible = not $DrawPile.visible
	if $DrawPile.visible:
		refresh_draw_pile_display()

func toggle_discard_view():
	$DiscardPile.visible = not $DiscardPile.visible
	if $DiscardPile.visible:
		refresh_discard_pile_display()


func refresh_relics_display() -> void:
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

func refresh_draw_pile_display():
	var container = $DrawPile/ScrollContainer/DrawPile2 if has_node("DrawPile/ScrollContainer/DrawPile2") else $DrawPile
	
	for child in container.get_children():
		if child.has_meta("card_data") or child.has_method("set_card"):
			child.queue_free()
		
	for card_data in deck:
		var card_preview = CARD_SCENE.instantiate()
		container.add_child(card_preview)
		card_preview.set_card(card_data["name"], card_data["value"], card_data["texture"])
		card_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE

func refresh_discard_pile_display():
	var container = $DiscardPile/ScrollContainer/DiscardPile2 if has_node("DiscardPile/ScrollContainer/DiscardPile2") else $DiscardPile
	
	for child in container.get_children():
		if child.has_meta("card_data") or child.has_method("set_card"):
			child.queue_free()
		
	for card_data in disc:
		var card_preview = CARD_SCENE.instantiate()
		container.add_child(card_preview)
		card_preview.set_card(card_data["name"], card_data["value"], card_data["texture"])
		card_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE

func next_turn():
	GameManager.balance += current_score
	
	for child in $Hand.get_children():
		if child.has_meta("card_data"):
			disc.append(child.get_meta("card_data"))
		child.queue_free()
	
	for child in $PlayedCards.get_children():
		if child.has_meta("card_data"):
			disc.append(child.get_meta("card_data"))
		child.queue_free()
		
	hand_count = 0
	current_score = 0
	
	if deck.is_empty():
		if GameManager.current_round >= 5:
			GameManager.current_round = 1
			get_tree().change_scene_to_file("res://scenes/LevelSummary.tscn")
		else:
			GameManager.current_round += 1
			start_level()
		return
	
	$Info.text = "Next turn started! Cards drawn."
	draw()
	update_ui()
	
	if $DiscardPile.visible:
		refresh_discard_pile_display()
	if $DrawPile.visible:
		refresh_draw_pile_display()


func select_card(card):
	if card.get_parent() == $Hand:
		if $PlayedCards.get_child_count() >= MAX_PLAYED_CARDS:
			return
		
		card.reparent($PlayedCards)
		hand_count -= 1
	
	elif card.get_parent() == $PlayedCards:
		card.reparent($Hand)
		hand_count += 1
		
		var hand_cards = $Hand.get_children()
		
		hand_cards.sort_custom(func(a, b):
			return a.get_meta("original_index", 0) < b.get_meta("original_index", 0)
		)
		
		for i in range(hand_cards.size()):
			$Hand.move_child(hand_cards[i], i)
	
	update_score()


func update_score() -> void:
	var color_sums: Dictionary = {"r": 0, "b": 0, "y": 0, "w": 0}
	var color_counts: Dictionary = {"r": 0, "b": 0, "y": 0, "w": 0}
	
	for card in $PlayedCards.get_children():
		var c_name = card.card_name.to_lower()
		var c_value = card.card_value
		
		for color_key in color_sums.keys():
			if color_key in c_name:
				var final_card_value = c_value
				
				if color_key == "r" and GameManager.has_relic("bee_red_flat"): final_card_value += 2
				elif color_key == "b" and GameManager.has_relic("bee_blue_flat"): final_card_value += 2
				elif color_key == "y" and GameManager.has_relic("bee_yellow_flat"): final_card_value += 2
				elif color_key == "w" and GameManager.has_relic("bee_white_flat"): final_card_value += 2
				
				color_sums[color_key] += final_card_value
				color_counts[color_key] += c_name.count(color_key)

	current_score = 0
	for color_key in color_sums.keys():
		var sum_val = color_sums[color_key]
		var count_val = color_counts[color_key]
		if count_val > 0:
			var color_score = sum_val * count_val
			
			if color_key == "r" and GameManager.has_relic("bee_red_mult"): color_score *= 1.25
			elif color_key == "b" and GameManager.has_relic("bee_blue_mult"): color_score *= 1.25
			elif color_key == "y" and GameManager.has_relic("bee_yellow_mult"): color_score *= 1.25
			elif color_key == "w" and GameManager.has_relic("bee_white_mult"): color_score *= 1.25
			
			current_score += int(color_score)

	if GameManager.has_relic("bee_global_mult"):
		current_score = int(current_score * 1.1)

	update_ui()


func update_ui() -> void:
	var current_benchmark = GameManager.get_benchmark_cost(GameManager.current_level)
	$BalanceLabel.text = "Nectar: " + str(GameManager.balance)
	$BenchmarkLabel.text = "Benchmark: " + str(current_benchmark)
	$LevelLabel.text = "Level: " + str(GameManager.current_level)
	$RoundLabel.text = "Round: " + str(GameManager.current_round) + "/5"

	var target_per_turn = (current_benchmark / 5) / ((GameManager.player_deck.size()) / 5)
	
	if current_score < target_per_turn:
		$BalanceLabel.add_theme_color_override("font_color", Color.INDIAN_RED)
	else:
		$BalanceLabel.add_theme_color_override("font_color", Color.LIGHT_GREEN)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if $DrawPile.visible:
			$DrawPile.visible = false
			get_viewport().set_input_as_handled()
		elif $DiscardPile.visible:
			$DiscardPile.visible = false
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
