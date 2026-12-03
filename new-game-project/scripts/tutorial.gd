extends Control

const CARD_SCENE = preload("res://scenes/Card.tscn")
const PAUSE_MENU_SCENE = preload("res://scenes/PauseMenu.tscn")

@export var master_sheets: Array[Texture2D]

const CARD_WIDTH = 696
const CARD_HEIGHT = 822
const SPACING_X = 6.7
const SPACING_Y = 5.6

var turn1_card_names = ["bs1", "ys1", "wrs1", "ybs1", "ywrs1"]
var turn2_card_names = ["rs1", "brs1", "ws1", "wrbs1", "wys1"]

var current_score: int = 0
var total_nectar: int = 0

# need to add: explanation of 2/3 colour cards, not showing total score, nectar changing colour, draw and discard pile, explanation of a level and relics
enum Step {
	DRAW_T1,
	T1_PLAY_FIRST,
	T1_PLAY_SECOND,
	T1_PLAY_THIRD,
	T1_END_TURN,
	T2_INTRO,
	T2_PLAY_CARDS,
	T2_END_TURN,
	FINISHED
}

var current_step: Step = Step.DRAW_T1

func _ready() -> void:
	setup_card_textures()
	
	if has_node("NextTurnButton"):
		$NextTurnButton.visible = false
		$NextTurnButton.pressed.connect(_on_next_turn_pressed)
		
	update_score()
	start_turn_1()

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

func spawn_hand(card_names: Array) -> void:
	for child in $Hand.get_children():
		child.queue_free()
		
	for c_name in card_names:
		for card_data in GameManager.all_cards:
			if card_data["name"] == c_name:
				var data_copy = card_data.duplicate()
				var card = CARD_SCENE.instantiate()
				$Hand.add_child(card)
				card.set_card(data_copy["name"], data_copy["value"], data_copy.get("texture", null))
				card.set_meta("card_data", data_copy)
				card.card_selected.connect(_on_card_selected)
				break

func start_turn_1() -> void:
	spawn_hand(turn1_card_names)
	current_step = Step.T1_PLAY_FIRST
	update_instructions("Welcome to the tutorial!\nWe drew 5 cards. First, play the yellow card.")

func start_turn_2() -> void:
	spawn_hand(turn2_card_names)
	current_step = Step.T2_PLAY_CARDS
	if has_node("NextTurnButton"):
		$NextTurnButton.visible = false
	update_instructions("Turn 2! New cards drawn.\nNow try playing up to 3 cards of your choice to test combos!")

func update_instructions(text: String) -> void:
	if has_node("InstructionLabel"):
		$InstructionLabel.text = text

func _on_card_selected(card) -> void:
	var parent = card.get_parent()
	
	if parent == $Hand:
		if $PlayedCards.get_child_count() >= 3:
			return
			
		if current_step == Step.T1_PLAY_FIRST:
			if card.card_name != "ys1":
				update_instructions("Try playing the single yellow card first!")
				return
				
			card.reparent($PlayedCards)
			current_step = Step.T1_PLAY_SECOND
			update_score()
			update_instructions("Good job! Notice your score updated.\nNow, play the yellow-blue card!")
		
		elif current_step == Step.T1_PLAY_SECOND:
			if card.card_name != "ybs1":
				update_instructions("Now select the yellow-blue card!")
				return
				
			card.reparent($PlayedCards)
			current_step = Step.T1_PLAY_THIRD
			update_score()
			update_instructions("Amazing! Card values of a color are summed and multiplied by how many times that color appears.\nNow play the 3-color card!")
		
		elif current_step == Step.T1_PLAY_THIRD:
			if card.card_name != "ywrs1":
				update_instructions("Choose the last card with yellow on it!")
				return
				
			card.reparent($PlayedCards)
			current_step = Step.T1_END_TURN
			update_score()
			update_instructions("That's 3 cards – the maximum limit per turn!\nClick 'End Turn' to bank your points.")
			
			if has_node("NextTurnButton"):
				$NextTurnButton.visible = true
				$NextTurnButton.text = "End Turn"
				
		elif current_step == Step.T2_PLAY_CARDS:
			card.reparent($PlayedCards)
			update_score()
			
			if has_node("NextTurnButton"):
				$NextTurnButton.visible = true
				$NextTurnButton.text = "End Turn"
				
			if $PlayedCards.get_child_count() == 3:
				update_instructions("Great combo! You reached the 3-card limit.\nClick 'End Turn' to finish Turn 2.")

	elif parent == $PlayedCards:
		if current_step in [Step.T1_PLAY_SECOND, Step.T1_PLAY_THIRD, Step.T1_END_TURN]:
			return
			
		card.reparent($Hand)
		update_score()
		
		if current_step == Step.T2_PLAY_CARDS and $PlayedCards.get_child_count() == 0:
			if has_node("NextTurnButton"):
				$NextTurnButton.visible = false

func update_score() -> void:
	var color_sums: Dictionary = {"r": 0, "b": 0, "y": 0, "w": 0}
	var color_counts: Dictionary = {"r": 0, "b": 0, "y": 0, "w": 0}
	
	for card in $PlayedCards.get_children():
		if card.is_queued_for_deletion():
			continue
			
		var c_name = card.card_name.to_lower()
		var c_value = card.card_value
		
		for color_key in color_sums.keys():
			if color_key in c_name:
				color_sums[color_key] += c_value
				color_counts[color_key] += c_name.count(color_key)

	current_score = 0
	for color_key in color_sums.keys():
		var sum_val = color_sums[color_key]
		var count_val = color_counts[color_key]
		if count_val > 0:
			current_score += sum_val * count_val

	if has_node("ScoreLabel"):
		$ScoreLabel.text = "Turn Score: " + str(current_score)
	if has_node("BalanceLabel"):
		$BalanceLabel.text = "Total Nectar: " + str(total_nectar)

func clear_board() -> void:
	for child in $PlayedCards.get_children():
		child.queue_free()
	for child in $Hand.get_children():
		child.queue_free()

func _on_next_turn_pressed() -> void:
	if current_step == Step.T1_END_TURN:
		total_nectar += current_score
		current_score = 0
		clear_board()
		update_score()
		
		current_step = Step.T2_INTRO
		update_instructions("Turn 1 complete! Your score was added to Total Nectar.\nIn the real game, you have 5 turns per round to reach the benchmark.\nClick 'Next' to start Turn 2.")
		if has_node("NextTurnButton"):
			$NextTurnButton.text = "Next"
			
	elif current_step == Step.T2_INTRO:
		start_turn_2()
		
	elif current_step == Step.T2_PLAY_CARDS:
		total_nectar += current_score
		current_score = 0
		clear_board()
		update_score()
		
		current_step = Step.FINISHED
		update_instructions("Awesome! You earned " + str(total_nectar) + " Nectar in total.\nYou're ready to play the real game!")
		if has_node("NextTurnButton"):
			$NextTurnButton.text = "Back to Menu"
			
	elif current_step == Step.FINISHED:
		get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause() -> void:
	if get_tree().root.has_node("PauseMenu"):
		return
		
	var pause_instance = PAUSE_MENU_SCENE.instantiate()
	pause_instance.name = "PauseMenu"
	get_tree().root.add_child(pause_instance)
	get_tree().paused = true
