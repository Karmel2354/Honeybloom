extends Node

const SAVE_PATH = "user://savegame.json"
const BEES_FOLDER = "res://data/bees/"

const CARD_WIDTH = 696
const CARD_HEIGHT = 822
const SPACING_X = 6.7
const SPACING_Y = 5.6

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
var saved_shop_offers: Array = []

var all_bees: Dictionary = {}

var player_deck: Array[String] = [
	"rs1", "bs1", "ys1", "ws1", "ybs1",
	"wys1", "wrs1", "brs1", "wrbs1", "ywrs1"
]

func _ready() -> void:
	benchmarks.append(50)
	benchmarks.append(350)
	benchmarks.append(850)
	for x in range(3, 50):
		benchmarks.append(450 * x - 50)
	
	setup_card_textures()
	load_all_bees()
	load_game()

func setup_card_textures() -> void:
	for card_data in all_cards:
		var sheet_index = card_data.get("sheet", 0)
		if sheet_index >= master_sheets.size() or master_sheets[sheet_index] == null:
			continue
		
		var atlas_tex = AtlasTexture.new()
		atlas_tex.atlas = master_sheets[sheet_index]
		
		var x_pos = card_data["col"] * (CARD_WIDTH + SPACING_X)
		var y_pos = card_data["row"] * (CARD_HEIGHT + SPACING_Y)
		
		atlas_tex.region = Rect2(x_pos, y_pos, CARD_WIDTH, CARD_HEIGHT)
		card_data["texture"] = atlas_tex

func load_all_bees() -> void:
	all_bees.clear()
	var dir = DirAccess.open(BEES_FOLDER)
	if not dir:
		push_warning("Brak folderu z pszczołami: " + BEES_FOLDER)
		return
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and (file_name.ends_with(".tres") or file_name.ends_with(".tres.remap")):
			var clean_name = file_name.trim_suffix(".remap")
			var bee_res = load(BEES_FOLDER + clean_name) as BeeData
			if bee_res:
				var auto_id = clean_name.get_basename()
				bee_res.id = auto_id
				all_bees[auto_id] = bee_res
		file_name = dir.get_next()

func get_bee(bee_id: String) -> BeeData:
	return all_bees.get(bee_id, null)

func has_relic(relic_id: String) -> bool:
	return relic_id in player_relics

func get_random_unlocked_bee() -> String:
	var pool: Array[String] = []
	for bee_id in all_bees.keys():
		if not has_relic(bee_id):
			pool.append(bee_id)
	if pool.size() > 0:
		pool.shuffle()
		return pool[0]
	return ""


func get_color_flat_bonus(color_key: String) -> int:
	var bonus := 0
	for relic_id in player_relics:
		var bee := get_bee(relic_id)
		if bee and bee.effect_type == BeeData.EffectType.COLOR_FLAT and bee.target_color == color_key:
			bonus += int(bee.value)
	return bonus

func get_color_mult_bonus(color_key: String) -> float:
	var mult := 1.0
	for relic_id in player_relics:
		var bee := get_bee(relic_id)
		if bee and bee.effect_type == BeeData.EffectType.COLOR_MULT and bee.target_color == color_key:
			mult *= bee.value
	return mult

func get_global_mult_bonus() -> float:
	var mult := 1.0
	for relic_id in player_relics:
		var bee := get_bee(relic_id)
		if bee and bee.effect_type == BeeData.EffectType.GLOBAL_MULT:
			mult *= bee.value
	return mult

func get_round_start_gold_bonus() -> int:
	var bonus := 0
	for relic_id in player_relics:
		var bee := get_bee(relic_id)
		if bee and bee.effect_type == BeeData.EffectType.ROUND_START_GOLD:
			bonus += int(bee.value)
	return bonus

func get_benchmark_cost(level: int) -> int:
	var index = level - 1
	if index >= 0 and index < benchmarks.size():
		return benchmarks[index]
	return benchmarks[benchmarks.size() - 1]

# --- ZAPIS I ODCZYT GRY ---

func save_game() -> void:
	var save_dict = {
		"balance": balance,
		"current_level": current_level,
		"current_round": current_round,
		"player_deck": player_deck,
		"player_relics": player_relics,
		"current_scene_state": current_scene_state,
		"saved_shop_offers": saved_shop_offers
	}
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_dict))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json = JSON.new()
		if json.parse(file.get_as_text()) == OK:
			var save_data = json.get_data()
			if typeof(save_data) == TYPE_DICTIONARY:
				balance = int(save_data.get("balance", balance))
				current_level = int(save_data.get("current_level", current_level))
				current_round = int(save_data.get("current_round", current_round))
				current_scene_state = str(save_data.get("current_scene_state", "main"))
				saved_shop_offers = save_data.get("saved_shop_offers", [])
				
				if save_data.has("player_deck") and typeof(save_data["player_deck"]) == TYPE_ARRAY:
					player_deck.clear()
					for card_name in save_data["player_deck"]:
						player_deck.append(str(card_name))
						
				if save_data.has("player_relics") and typeof(save_data["player_relics"]) == TYPE_ARRAY:
					player_relics.clear()
					for relic in save_data["player_relics"]:
						player_relics.append(str(relic))

func clear_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	balance = 0
	current_level = 1
	current_round = 1
	current_scene_state = "main"
	saved_shop_offers.clear()
	player_deck = [
		"rs1", "bs1", "ys1", "ws1", "ybs1",
		"wys1", "wrs1", "brs1", "wrbs1", "ywrs1"
	]
	player_relics.clear()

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
