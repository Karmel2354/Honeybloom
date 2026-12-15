extends Node

const SAVE_PATH := "user://savegame.json"
const BEES_FOLDER := "res://data/bees/"
const SAVE_VERSION := 1

const CARD_WIDTH := 696
const CARD_HEIGHT := 822
const SPACING_X := 6.7
const SPACING_Y := 5.6

@export var master_sheets: Array[Texture2D] = [
	preload("res://assets/cards/colourdeckbuilder_cardart-batch1.png"),
	preload("res://assets/cards/colourdeckbuilder_cardart-batch2.png"),
	preload("res://assets/cards/colourdeckbuilder_cardart-batch3.png"),
	preload("res://assets/cards/colourdeckbuilder_cardart-batch4.png"),
	preload("res://assets/cards/colourdeckbuilder_cardart-batch5.png"),
	preload("res://assets/cards/colourdeckbuilder_cardart-batch6.png")
]

var current_level: int = 1
var current_round: int = 1
var balance: int = 0

var benchmarks: Array[int] = []

var player_relics: Array[String] = []
var current_scene_state: String = "main"
var saved_shop_offers: Array[String] = []

var all_bees: Dictionary = {}

var player_deck: Array[String] = [
	"rs1", "bs1", "ys1", "ws1", "ybs1",
	"wys1", "wrs1", "brs1", "wrbs1", "ywrs1"
]


func _ready() -> void:
	_setup_benchmarks()
	_setup_card_textures()
	load_all_bees()
	load_game()


func _setup_benchmarks() -> void:
	benchmarks.clear()

	benchmarks.append(50)
	benchmarks.append(350)
	benchmarks.append(850)

	for x in range(3, 50):
		benchmarks.append(450 * x - 50)


func setup_card_textures() -> void:
	for card_data in all_cards:
		var sheet_index: int = int(card_data.get("sheet", 0))

		if sheet_index < 0 or sheet_index >= master_sheets.size():
			continue

		if master_sheets[sheet_index] == null:
			continue

		var atlas_texture := AtlasTexture.new()
		atlas_texture.atlas = master_sheets[sheet_index]

		var x_pos: float = card_data["col"] * (CARD_WIDTH + SPACING_X)
		var y_pos: float = card_data["row"] * (CARD_HEIGHT + SPACING_Y)

		atlas_texture.region = Rect2(
			x_pos,
			y_pos,
			CARD_WIDTH,
			CARD_HEIGHT
		)

		card_data["texture"] = atlas_texture


func _setup_card_textures() -> void:
	setup_card_textures()


func get_card(card_id: String) -> Dictionary:
	for card_data in all_cards:
		if str(card_data.get("name", "")) == card_id:
			return card_data

	return {}


func load_all_bees() -> void:
	all_bees.clear()

	var directory := DirAccess.open(BEES_FOLDER)

	if directory == null:
		push_warning("Nie znaleziono folderu pszczół: " + BEES_FOLDER)
		return

	directory.list_dir_begin()

	var file_name := directory.get_next()

	while file_name != "":
		if not directory.current_is_dir():
			var clean_name := file_name.trim_suffix(".remap")

			if clean_name.ends_with(".tres"):
				var resource_path := BEES_FOLDER + clean_name
				var bee := load(resource_path) as BeeData

				if bee != null:
					var bee_id := clean_name.get_basename()

					if all_bees.has(bee_id):
						push_warning("Powtórzone ID pszczoły: " + bee_id)
					else:
						if bee.id.is_empty():
							bee.id = bee_id
						elif bee.id != bee_id:
							push_warning(
								"ID pszczoły nie zgadza się z nazwą pliku: "
								+ bee_id
							)

						all_bees[bee_id] = bee

		file_name = directory.get_next()

	directory.list_dir_end()


func get_bee(bee_id: String) -> BeeData:
	return all_bees.get(bee_id, null)


func has_relic(relic_id: String) -> bool:
	return relic_id in player_relics


func get_random_unlocked_bee() -> String:
	var pool: Array[String] = []

	for bee_id in all_bees.keys():
		if not has_relic(bee_id):
			pool.append(bee_id)

	if pool.is_empty():
		return ""

	pool.shuffle()
	return pool[0]


func get_color_flat_bonus(color_key: String) -> int:
	var bonus := 0

	for relic_id in player_relics:
		var bee := get_bee(relic_id)

		if bee == null:
			continue

		if bee.effect_type == BeeData.EffectType.COLOR_FLAT:
			if bee.target_color == color_key:
				bonus += int(bee.value)

	return bonus


func get_color_mult_bonus(color_key: String) -> float:
	var multiplier := 1.0

	for relic_id in player_relics:
		var bee := get_bee(relic_id)

		if bee == null:
			continue

		if bee.effect_type == BeeData.EffectType.COLOR_MULT:
			if bee.target_color == color_key:
				multiplier *= bee.value

	return multiplier


func get_global_mult_bonus() -> float:
	var multiplier := 1.0

	for relic_id in player_relics:
		var bee := get_bee(relic_id)

		if bee == null:
			continue

		if bee.effect_type == BeeData.EffectType.GLOBAL_MULT:
			multiplier *= bee.value

	return multiplier


func get_round_start_gold_bonus() -> int:
	var bonus := 0

	for relic_id in player_relics:
		var bee := get_bee(relic_id)

		if bee == null:
			continue

		if bee.effect_type == BeeData.EffectType.ROUND_START_GOLD:
			bonus += int(bee.value)

	return bonus


func get_benchmark_cost(level: int) -> int:
	var index := level - 1

	if benchmarks.is_empty():
		return 0

	if index < 0:
		return benchmarks[0]

	if index >= benchmarks.size():
		return benchmarks[benchmarks.size() - 1]

	return benchmarks[index]


func save_game() -> void:
	var save_data := {
		"version": SAVE_VERSION,
		"balance": balance,
		"current_level": current_level,
		"current_round": current_round,
		"player_deck": player_deck,
		"player_relics": player_relics,
		"current_scene_state": current_scene_state,
		"saved_shop_offers": saved_shop_offers
	}

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)

	if file == null:
		push_error("Nie udało się otworzyć pliku zapisu.")
		return

	file.store_string(JSON.stringify(save_data))


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)

	if file == null:
		push_error("Nie udało się odczytać pliku zapisu.")
		return

	var json := JSON.new()
	var parse_result := json.parse(file.get_as_text())

	if parse_result != OK:
		push_error("Plik zapisu zawiera niepoprawny JSON.")
		return

	var save_data = json.get_data()

	if typeof(save_data) != TYPE_DICTIONARY:
		push_error("Niepoprawny format danych zapisu.")
		return

	balance = max(0, int(save_data.get("balance", balance)))
	current_level = max(1, int(save_data.get("current_level", current_level)))
	current_round = clampi(int(save_data.get("current_round", current_round)), 1, 5)

	current_scene_state = str(
		save_data.get("current_scene_state", "main")
	)

	var saved_deck = save_data.get("player_deck", player_deck)

	if typeof(saved_deck) == TYPE_ARRAY:
		var valid_deck: Array[String] = []

		for card_id in saved_deck:
			var id := str(card_id)

			if not get_card(id).is_empty():
				valid_deck.append(id)

		if not valid_deck.is_empty():
			player_deck = valid_deck

	var saved_relics = save_data.get("player_relics", [])

	if typeof(saved_relics) == TYPE_ARRAY:
		player_relics.clear()

		for relic_id in saved_relics:
			var id := str(relic_id)

			if all_bees.has(id) and id not in player_relics:
				player_relics.append(id)

	var offers = save_data.get("saved_shop_offers", [])

	if typeof(offers) == TYPE_ARRAY:
		saved_shop_offers.clear()

		for offer in offers:
			saved_shop_offers.append(str(offer))


func clear_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(
			ProjectSettings.globalize_path(SAVE_PATH)
		)

	balance = 0
	current_level = 1
	current_round = 1
	current_scene_state = "main"

	saved_shop_offers.clear()
	player_relics.clear()

	player_deck = [
		"rs1", "bs1", "ys1", "ws1", "ybs1",
		"wys1", "wrs1", "brs1", "wrbs1", "ywrs1"
	]


# wszystkie karty
var all_cards = [
	{"name": "rs1", "value": 10, "sheet": 0, "col": 0, "row": 0},
	{"name": "bs1", "value": 10, "sheet": 0, "col": 1, "row": 0},
	{"name": "ys1", "value": 10, "sheet": 0, "col": 2, "row": 0},
	{"name": "ws1", "value": 10, "sheet": 0, "col": 3, "row": 0},
	{"name": "ybs1", "value": 4, "sheet": 0, "col": 4, "row": 0},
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
	
	{"name": "wys1", "value": 4, "sheet": 1, "col": 0, "row": 0},
	{"name": "bw1", "value": 4, "sheet": 1, "col": 1, "row": 0},
	{"name": "wrs1", "value": 4, "sheet": 1, "col": 2, "row": 0},
	{"name": "brs1", "value": 4, "sheet": 1, "col": 3, "row": 0},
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
	{"name": "wrbs1", "value": 2, "sheet": 4, "col": 3, "row": 0},
	{"name": "ywrs1", "value": 2, "sheet": 4, "col": 4, "row": 0},
	{"name": "wwb2", "value": 3, "sheet": 4, "col": 0, "row": 1},
	{"name": "wwy2", "value": 3, "sheet": 4, "col": 1, "row": 1},
	{"name": "rby2", "value": 3, "sheet": 4, "col": 2, "row": 1},
	{"name": "wrb2", "value": 3, "sheet": 4, "col": 3, "row": 1},
	{"name": "ywr2", "value": 3, "sheet": 4, "col": 4, "row": 1},
	
	{"name": "byw1", "value": 2, "sheet": 5, "col": 0, "row": 0},
	{"name": "byw2", "value": 3, "sheet": 5, "col": 0, "row": 1},
	{"name": "byw3", "value": 4, "sheet": 5, "col": 0, "row": 2},
	
	# powtorzenie singli kazdego koloru
	{"name": "r1", "value": 10, "sheet": 5, "col": 1, "row": 0},
	{"name": "b1", "value": 10, "sheet": 5, "col": 2, "row": 0},
	{"name": "y1", "value": 10, "sheet": 5, "col": 3, "row": 0},
	{"name": "w1", "value": 10, "sheet": 5, "col": 4, "row": 0},
	{"name": "r2", "value": 15, "sheet": 0, "col": 0, "row": 1},
	{"name": "b2", "value": 15, "sheet": 0, "col": 1, "row": 1},
	{"name": "y2", "value": 15, "sheet": 0, "col": 2, "row": 1},
	{"name": "w2", "value": 15, "sheet": 0, "col": 3, "row": 1},
	{"name": "r3", "value": 20, "sheet": 0, "col": 0, "row": 2},
	{"name": "b3", "value": 20, "sheet": 0, "col": 1, "row": 2},
	{"name": "y3", "value": 20, "sheet": 0, "col": 2, "row": 2},
	{"name": "w3", "value": 20, "sheet": 0, "col": 3, "row": 2},
]
