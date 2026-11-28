extends Control

const CARD_SCENE = preload("res://scenes/Card.tscn")

@export var master_sheets: Array[Texture2D]

var deck = [
	{"name": "r1", "value": 10, "sheet": 0, "col": 0, "row": 0},
	{"name": "b1", "value": 10, "sheet": 0, "col": 1, "row": 0},
	{"name": "y1", "value": 10, "sheet": 0, "col": 2, "row": 0},
	{"name": "w1", "value": 10, "sheet": 0, "col": 3, "row": 0},
	{"name": "yb1", "value": 4, "sheet": 0, "col": 4, "row": 0},
	{"name": "r2", "value": 15, "sheet": 0, "col": 0, "row": 1},
	{"name": "b2", "value": 15, "sheet": 0, "col": 1, "row": 1},
	{"name": "y2", "value": 15, "sheet": 0, "col": 2, "row": 1},
	{"name": "w2", "value": 15, "sheet": 0, "col": 3, "row": 1},
	{"name": "yb2", "value": 6, "sheet": 0, "col": 4, "row": 1},
	{"name": "r3", "value": 20, "sheet": 0, "col": 0, "row": 2},
	{"name": "b3", "value": 20, "sheet": 0, "col": 1, "row": 2},
	{"name": "y3", "value": 20, "sheet": 0, "col": 2, "row": 2},
	{"name": "w3", "value": 20, "sheet": 0, "col": 3, "row": 2},
	{"name": "yb3", "value": 8, "sheet": 0, "col": 4, "row": 2},
	
	{"name": "wy1", "value": 4, "sheet": 1, "col": 0, "row": 0},
	{"name": "bw1", "value": 4, "sheet": 1, "col": 1, "row": 0},
	{"name": "wr1", "value": 4, "sheet": 1, "col": 2, "row": 0},
	{"name": "br1", "value": 4, "sheet": 1, "col": 3, "row": 0},
	{"name": "ry1", "value": 4, "sheet": 1, "col": 4, "row": 0},
	{"name": "wy2", "value": 6, "sheet": 1, "col": 0, "row": 1},
	{"name": "bw2", "value": 6, "sheet": 1, "col": 1, "row": 1},
	{"name": "wr2", "value": 6, "sheet": 1, "col": 2, "row": 1},
	{"name": "br2", "value": 6, "sheet": 1, "col": 3, "row": 1},
	{"name": "ry2", "value": 6, "sheet": 1, "col": 4, "row": 1},
	{"name": "wy3", "value": 8, "sheet": 1, "col": 0, "row": 2},
	{"name": "bw3", "value": 8, "sheet": 1, "col": 1, "row": 2},
	{"name": "wr3", "value": 8, "sheet": 1, "col": 2, "row": 2},
	{"name": "br3", "value": 8, "sheet": 1, "col": 3, "row": 2},
	{"name": "ry3", "value": 8, "sheet": 1, "col": 4, "row": 2},
	
	{"name": "rrb1", "value": 2, "sheet": 2, "col": 0, "row": 0},
	{"name": "rry1", "value": 2, "sheet": 2, "col": 1, "row": 0},
	{"name": "rrw1", "value": 2, "sheet": 2, "col": 2, "row": 0},
	{"name": "bbr1", "value": 2, "sheet": 2, "col": 3, "row": 0},
	{"name": "bby1", "value": 2, "sheet": 2, "col": 4, "row": 0},
	{"name": "rrb2", "value": 3, "sheet": 2, "col": 0, "row": 1},
	{"name": "rry2", "value": 3, "sheet": 2, "col": 1, "row": 1},
	{"name": "rrw2", "value": 3, "sheet": 2, "col": 2, "row": 1},
	{"name": "bbr2", "value": 3, "sheet": 2, "col": 3, "row": 1},
	{"name": "bby2", "value": 3, "sheet": 2, "col": 4, "row": 1},
	{"name": "rrb3", "value": 4, "sheet": 2, "col": 0, "row": 2},
	{"name": "rry3", "value": 4, "sheet": 2, "col": 1, "row": 2},
	{"name": "rrw3", "value": 4, "sheet": 2, "col": 2, "row": 2},
	{"name": "bbr3", "value": 4, "sheet": 2, "col": 3, "row": 2},
	{"name": "bby3", "value": 4, "sheet": 2, "col": 4, "row": 2},
	
	{"name": "bbw1", "value": 2, "sheet": 3, "col": 0, "row": 0},
	{"name": "yyr1", "value": 2, "sheet": 3, "col": 1, "row": 0},
	{"name": "yyb1", "value": 2, "sheet": 3, "col": 2, "row": 0},
	{"name": "yyw1", "value": 2, "sheet": 3, "col": 3, "row": 0},
	{"name": "wwr1", "value": 2, "sheet": 3, "col": 4, "row": 0},
	{"name": "bbw2", "value": 3, "sheet": 3, "col": 0, "row": 1},
	{"name": "yyr2", "value": 3, "sheet": 3, "col": 1, "row": 1},
	{"name": "yyb2", "value": 3, "sheet": 3, "col": 2, "row": 1},
	{"name": "yyw2", "value": 3, "sheet": 3, "col": 3, "row": 1},
	{"name": "wwr2", "value": 3, "sheet": 3, "col": 4, "row": 1},
	{"name": "bbw3", "value": 4, "sheet": 3, "col": 0, "row": 2},
	{"name": "yyr3", "value": 4, "sheet": 3, "col": 1, "row": 2},
	{"name": "yyb3", "value": 4, "sheet": 3, "col": 2, "row": 2},
	{"name": "yyw3", "value": 4, "sheet": 3, "col": 3, "row": 2},
	{"name": "wwr3", "value": 4, "sheet": 3, "col": 4, "row": 2},
	
	{"name": "wwb1", "value": 2, "sheet": 4, "col": 0, "row": 0},
	{"name": "wwy1", "value": 2, "sheet": 4, "col": 1, "row": 0},
	{"name": "rby1", "value": 2, "sheet": 4, "col": 2, "row": 0},
	{"name": "wrb1", "value": 2, "sheet": 4, "col": 3, "row": 0},
	{"name": "ywr1", "value": 2, "sheet": 4, "col": 4, "row": 0},
	{"name": "wwb2", "value": 3, "sheet": 4, "col": 0, "row": 1},
	{"name": "wwy2", "value": 3, "sheet": 4, "col": 1, "row": 1},
	{"name": "rby2", "value": 3, "sheet": 4, "col": 2, "row": 1},
	{"name": "wrb2", "value": 3, "sheet": 4, "col": 3, "row": 1},
	{"name": "ywr2", "value": 3, "sheet": 4, "col": 4, "row": 1},
	
	{"name": "byw1", "value": 2, "sheet": 5, "col": 0, "row": 0},
	{"name": "byw2", "value": 3, "sheet": 5, "col": 0, "row": 1},
	{"name": "byw3", "value": 4, "sheet": 5, "col": 0, "row": 2},
]

const MAX_PLAYED_CARDS: int = 3
const MAX_HAND_CARDS: int = 5

const CARD_WIDTH = 696
const CARD_HEIGHT = 822
const COLS = 5

const SPACING_X = 6.7
const SPACING_Y = 5.6

var hand_count: int = 0
var disc: Array = []
var balance: int = 0
var current_score: int = 0

func setup_card_textures() -> void:
	for card_data in deck:
		var sheet_index = card_data.get("sheet", 0)
		
		if sheet_index >= master_sheets.size() or master_sheets[sheet_index] == null:
			continue
		
		var atlas_tex = AtlasTexture.new()
		atlas_tex.atlas = master_sheets[sheet_index]
		
		var col = card_data["col"]
		var row = card_data["row"]
		
		var x_pos = col * (CARD_WIDTH + SPACING_X)
		var y_pos = row * (CARD_HEIGHT + SPACING_Y)
		
		atlas_tex.region = Rect2(x_pos, y_pos, CARD_WIDTH, CARD_HEIGHT)
		card_data["texture"] = atlas_tex

func _ready():
	setup_card_textures()
	deck.shuffle()

	if has_node("DrawButton"):
		$DrawButton.pressed.connect(toggle_draw_view)
	if has_node("DiscardButton"):
		$DiscardButton.pressed.connect(toggle_discard_view)
	if has_node("NextTurnButton"):
		$NextTurnButton.pressed.connect(next_turn)

	update_draw_pile_count()
	
	if has_node("DrawPile"):
		$DrawPile.visible = false
	if has_node("DiscardPile"):
		$DiscardPile.visible = false
		
	update_ui()
	
	draw()

func draw():
	if deck.is_empty():
		if has_node("Info"): $Info.text = "Deck is empty!"
		return

	var cards_to_draw = MAX_HAND_CARDS - hand_count

	for i in range(cards_to_draw):
		if deck.is_empty():
			break

		var card_data = deck.pop_back()
		var card = CARD_SCENE.instantiate()

		$Hand.add_child(card)
		card.set_card(card_data["name"], card_data["value"], card_data.get("texture", null))
		card.set_meta("card_data", card_data)
		card.card_selected.connect(select_card)
		
		hand_count += 1

	update_draw_pile_count()
	
	refresh_draw_pile_display()

func update_draw_pile_count():
	if has_node("DrawButton/CardAmount"):
		$DrawButton/CardAmount.text = str(deck.size())
	elif has_node("DrawPile/CardAmount"):
		$DrawPile/CardAmount.text = str(deck.size())

func toggle_draw_view():
	if not has_node("DrawPile"):
		return
	$DrawPile.visible = not $DrawPile.visible
	if $DrawPile.visible:
		refresh_draw_pile_display()

func toggle_discard_view():
	if not has_node("DiscardPile"):
		return
	$DiscardPile.visible = not $DiscardPile.visible
	if $DiscardPile.visible:
		refresh_discard_pile_display()

func refresh_draw_pile_display():
	var container = $DrawPile if not has_node("DrawPile/DrawPile2") else $DrawPile/DrawPile2
	
	for child in container.get_children():
		if child.has_meta("card_data") or child.has_method("set_card"):
			child.queue_free()
		
	for card_data in deck:
		var card_preview = CARD_SCENE.instantiate()
		container.add_child(card_preview)
		card_preview.set_card(card_data["name"], card_data["value"], card_data["texture"])
		card_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE

func refresh_discard_pile_display():
	var container = $DiscardPile if not has_node("DiscardPile/DiscardPile2") else $DiscardPile/DiscardPile2
	
	for child in container.get_children():
		if child.has_meta("card_data") or child.has_method("set_card"):
			child.queue_free()
		
	for card_data in disc:
		var card_preview = CARD_SCENE.instantiate()
		container.add_child(card_preview)
		card_preview.set_card(card_data["name"], card_data["value"], card_data["texture"])
		card_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE

func next_turn():
	balance += current_score
	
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
	if has_node("Info"): $Info.text = "Next turn started! Cards drawn."
	
	draw()
	
	update_ui()
	
	if has_node("DiscardPile") and $DiscardPile.visible:
		refresh_discard_pile_display()
	if has_node("DrawPile") and $DrawPile.visible:
		refresh_draw_pile_display()

func select_card(card):
	if card.get_parent() == $Hand:
		if $PlayedCards.get_child_count() >= MAX_PLAYED_CARDS:
			if has_node("Info"): $Info.text = "PlayedCards is full! (Max 3)"
			return
		
		if has_node("Info"): $Info.text = "Played: " + card.card_name
		card.set_highlighted(true)
		card.reparent($PlayedCards)
		hand_count -= 1
		
	elif card.get_parent() == $PlayedCards:
		if has_node("Info"): $Info.text = "Returned to hand: " + card.card_name
		card.set_highlighted(false)
		card.reparent($Hand)
		hand_count += 1
	
	update_score()

func update_score() -> void:
	var color_sums: Dictionary = {"r": 0, "b": 0, "y": 0, "w": 0}
	var color_counts: Dictionary = {"r": 0, "b": 0, "y": 0, "w": 0}
	
	for card in $PlayedCards.get_children():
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

	update_ui()

func update_ui() -> void:
	if has_node("ScoreLabel"):
		$ScoreLabel.text = "Score: " + str(current_score)
	if has_node("BalanceLabel"):
		$BalanceLabel.text = "Balance: " + str(balance)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
