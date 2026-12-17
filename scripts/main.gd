extends Control

@export var allow_empty_turns: bool = true

const CARD_SCENE = preload("res://scenes/Card.tscn")
const BEE_ICON_SCENE = preload("res://scenes/Bee.tscn")
const PAUSE_MENU_SCENE = preload("res://scenes/PauseMenu.tscn")

const MAX_PLAYED_CARDS := 3
const MAX_HAND_CARDS := 5
const MAX_ROUNDS := 5

var player_deck: Array[CardData] = []
var deck: Array[CardData] = []
var disc: Array[CardData] = []
var current_score: int = 0


func _ready() -> void:
	_setup_player_deck()
	_connect_signals()
	_hide_pile_views()
	refresh_bees_display()
	update_ui()
	start_level()


func _setup_player_deck() -> void:
	player_deck.clear()

	for card_id in GameManager.player_deck:
		var card_data: CardData = GameManager.get_card(card_id)

		if card_data == null:
			push_warning("Nie znaleziono karty: " + card_id)
			continue

		player_deck.append(card_data)


func _connect_signals() -> void:
	$DrawButton.pressed.connect(toggle_draw_view)
	$DiscardButton.pressed.connect(toggle_discard_view)
	$NextTurnButton.pressed.connect(next_turn)

	$DrawPile/CloseButton.pressed.connect(
		func(): $DrawPile.visible = false
	)

	$DiscardPile/CloseButton.pressed.connect(
		func(): $DiscardPile.visible = false
	)


func _hide_pile_views() -> void:
	$DrawPile.visible = false
	$DiscardPile.visible = false


func start_level() -> void:
	disc.clear()
	deck = player_deck.duplicate(true)
	deck.shuffle()

	_clear_container($Hand)
	_clear_container($PlayedCards)

	current_score = 0
	$NextTurnButton.text = "Next Turn"

	update_ui()
	draw_cards()


func draw_cards() -> void:
	var cards_to_draw := MAX_HAND_CARDS - $Hand.get_child_count()

	for i in range(cards_to_draw):
		if deck.is_empty():
			break

		var card_data: CardData = deck.pop_back()
		var card = CARD_SCENE.instantiate()

		$Hand.add_child(card)

		card.set_card(
			card_data.display_name,
			card_data.value,
			card_data.texture
		)

		card.set_meta("card_data", card_data)
		card.set_meta("original_index", $Hand.get_child_count() - 1)
		card.card_selected.connect(select_card)

	update_draw_pile_count()
	_refresh_visible_piles()

	if deck.is_empty():
		$NextTurnButton.text = "End Round"


func select_card(card: Control) -> void:
	if not is_instance_valid(card):
		return

	if card.get_parent() == $Hand:
		if $PlayedCards.get_child_count() >= MAX_PLAYED_CARDS:
			return

		card.reparent($PlayedCards)

	elif card.get_parent() == $PlayedCards:
		card.reparent($Hand)
		_sort_hand_by_original_index()

	else:
		return

	update_score()


func _sort_hand_by_original_index() -> void:
	var hand_cards := $Hand.get_children()

	hand_cards.sort_custom(
		func(a, b):
			return a.get_meta("original_index", 0) < b.get_meta("original_index", 0)
	)

	for i in range(hand_cards.size()):
		$Hand.move_child(hand_cards[i], i)


func update_score() -> void:
	var color_sums: Dictionary = {
		"r": 0,
		"b": 0,
		"y": 0,
		"w": 0
	}

	var color_counts: Dictionary = {
		"r": 0,
		"b": 0,
		"y": 0,
		"w": 0
	}

	for card in $PlayedCards.get_children():
		var card_data: CardData = card.get_meta("card_data")
		var card_value: int = card_data.value

		for color_key in color_sums.keys():
			var occurrences: int = card_data.color_pattern.count(color_key)

			if occurrences <= 0:
				continue

			var flat_bonus: int = GameManager.get_color_flat_bonus(color_key)

			color_sums[color_key] += card_value + flat_bonus
			color_counts[color_key] += occurrences

	current_score = 0

	for color_key in color_sums.keys():
		var sum_value: int = color_sums[color_key]
		var count_value: int = color_counts[color_key]

		if count_value == 0:
			continue

		var color_multiplier: float = GameManager.get_color_mult_bonus(color_key)
		var color_score: float = sum_value * count_value * color_multiplier

		current_score += int(color_score)

	current_score = int(
		current_score * GameManager.get_global_mult_bonus()
	)

	update_ui()


func next_turn() -> void:
	var played_cards_count := $PlayedCards.get_child_count()

	if played_cards_count == 0 and not allow_empty_turns:
		$Info.text = "Zagraj przynajmniej jedną kartę."
		return

	if played_cards_count > 0:
		GameManager.balance += current_score
		$Info.text = "Rozpoczęto następną turę."
	else:
		$Info.text = "Pominięto turę."

	_discard_current_cards()
	current_score = 0

	if deck.is_empty():
		_finish_round()
		return

	draw_cards()
	update_ui()


func _discard_current_cards() -> void:
	for container in [$Hand, $PlayedCards]:
		for card in container.get_children():
			if card.has_meta("card_data"):
				disc.append(card.get_meta("card_data"))

			card.free()


func _clear_container(container: Node) -> void:
	for child in container.get_children():
		child.free()



func _finish_round() -> void:
	if GameManager.current_round >= MAX_ROUNDS:
		GameManager.current_round = 1
		GameManager.current_scene_state = "level_summary"
		GameManager.save_game()
		get_tree().change_scene_to_file("res://scenes/LevelSummary.tscn")
		return

	GameManager.current_round += 1
	GameManager.save_game()

	start_level()


func update_draw_pile_count() -> void:
	$DrawButton/CardAmount.text = str(deck.size())


func update_ui() -> void:
	var benchmark := GameManager.get_benchmark_cost(
		GameManager.current_level
	)

	$BalanceLabel.text = "Nectar: " + str(GameManager.balance)
	$BenchmarkLabel.text = "Benchmark: " + str(benchmark)
	$LevelLabel.text = "Level: " + str(GameManager.current_level)
	$RoundLabel.text = "Round: " + str(GameManager.current_round) + "/5"

	var target_per_turn: float = float(benchmark) / MAX_ROUNDS
	target_per_turn /= max(1.0, float(GameManager.player_deck.size()) / MAX_HAND_CARDS)

	if current_score < target_per_turn:
		$BalanceLabel.add_theme_color_override(
			"font_color",
			Color.INDIAN_RED
		)
	else:
		$BalanceLabel.add_theme_color_override(
			"font_color",
			Color.LIGHT_GREEN
		)


func refresh_bees_display() -> void:
	var container = $BeeContainer
	_clear_container(container)

	for bee_id in GameManager.player_bees:
		var icon_node = BEE_ICON_SCENE.instantiate()
		container.add_child(icon_node)
		icon_node.setup_from_id(bee_id)


func toggle_draw_view() -> void:
	$DrawPile.visible = not $DrawPile.visible

	if $DrawPile.visible:
		refresh_draw_pile_display()


func toggle_discard_view() -> void:
	$DiscardPile.visible = not $DiscardPile.visible

	if $DiscardPile.visible:
		refresh_discard_pile_display()


func refresh_draw_pile_display() -> void:
	var container = $DrawPile/ScrollContainer/DrawPile2
	_clear_preview_cards(container)

	for card_data in deck:
		var preview = CARD_SCENE.instantiate()
		container.add_child(preview)

		preview.set_card(
			card_data.display_name,
			card_data.value,
			card_data.texture
		)

		preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview.set_meta("card_data", card_data)


func refresh_discard_pile_display() -> void:
	var container = $DiscardPile/ScrollContainer/DiscardPile2
	_clear_preview_cards(container)

	for card_data in disc:
		var preview = CARD_SCENE.instantiate()
		container.add_child(preview)

		preview.set_card(
			card_data.display_name,
			card_data.value,
			card_data.texture
		)

		preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview.set_meta("card_data", card_data)


func _refresh_visible_piles() -> void:
	if $DrawPile.visible:
		refresh_draw_pile_display()

	if $DiscardPile.visible:
		refresh_discard_pile_display()


func _clear_preview_cards(container: Node) -> void:
	for child in container.get_children():
		if child.has_meta("card_data"):
			child.queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return

	if $DrawPile.visible:
		$DrawPile.visible = false
	elif $DiscardPile.visible:
		$DiscardPile.visible = false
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
