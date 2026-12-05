extends Node

var current_level: int = 1
var current_round: int = 1
var balance: int = 0
var benchmarks: Array[int] = []
var player_relics: Array[String] = []
var current_scene_state: String = "main"
var saved_shop_offers: Array = []


func _ready() -> void:
	benchmarks.append(50)
	benchmarks.append(350)
	benchmarks.append(850)
	for x in range(3, 50):
		if x >= 3:
			benchmarks.append(450 * x - 50)
	
	setup_card_textures()
	load_game()

@export var master_sheets: Array[Texture2D] = [
	preload("res://assets/cards/colourdeckbuilder_cardart-batch1.png"),
	preload("res://assets/cards/colourdeckbuilder_cardart-batch2.png"),
	preload("res://assets/cards/colourdeckbuilder_cardart-batch3.png"),
	preload("res://assets/cards/colourdeckbuilder_cardart-batch4.png"),
	preload("res://assets/cards/colourdeckbuilder_cardart-batch5.png"),
	preload("res://assets/cards/colourdeckbuilder_cardart-batch6.png")
]


const CARD_WIDTH = 696
const CARD_HEIGHT = 822
const SPACING_X = 6.7
const SPACING_Y = 5.6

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

func get_benchmark_cost(level: int) -> int:
	var index = level - 1
	if index >= 0 and index < benchmarks.size():
		return benchmarks[index]
	
	return benchmarks[benchmarks.size() - 1]


func has_relic(relic_name: String) -> bool:
	return relic_name in player_relics


func get_random_unlocked_bee() -> String:
	var pool = []
	for bee_id in ALL_BEES.keys():
		if not has_relic(bee_id):
			pool.append(bee_id)
		
	if pool.size() > 0:
		pool.shuffle()
		return pool[0]
	return ""


# wszystkie relikty/pszczoly
const ALL_BEES = {
	"bee_red_flat": {"name": "Czerwona Robotnica", "desc": "+2 do bazy czerwonych kart"},
	"bee_blue_flat": {"name": "Niebieska Robotnica", "desc": "+2 do bazy niebieskich kart"},
	"bee_yellow_flat": {"name": "Żółta Robotnica", "desc": "+2 do bazy żółtych kart"},
	"bee_white_flat": {"name": "Biała Robotnica", "desc": "+2 do bazy białych kart"},
	
	"bee_red_mult": {"name": "Czerwona Królowa", "desc": "Mnożnik x1.25 dla czerwonych"},
	"bee_blue_mult": {"name": "Niebieska Królowa", "desc": "Mnożnik x1.25 dla niebieskich"},
	"bee_yellow_mult": {"name": "Żółta Królowa", "desc": "Mnożnik x1.25 dla żółtych"},
	"bee_white_mult": {"name": "Biała Królowa", "desc": "Mnożnik x1.25 dla białych"},
	
	"bee_golden_coin": {"name": "Złota Pszczoła", "desc": "+50 złota na start poziomu"},
	"bee_global_mult": {"name": "Złoty Ul", "desc": "Globalny mnożnik x1.1 do wyniku"}
}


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

# talia gracza
var player_deck: Array[String] = [
	"rs1", "bs1", "ys1", "ws1", "ybs1",
	"wys1", "wrs1", "brs1", "wrbs1", "ywrs1"
]


# save'owanie gry
const SAVE_PATH = "user://savegame.json"

func save_game() -> void:
	# wszystko co jest zapisywane
	var save_dict = {
		"balance": balance,
		"current_level": current_level,
		"current_round": current_round,
		"player_deck": player_deck,
		"player_relics": player_relics,
		"current_scene_state": current_scene_state,
		"saved_shop_offers": saved_shop_offers
	}
	
	var json_string = JSON.stringify(save_dict)
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(json_string)

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		print("Brak pliku zapisu.")
		return
		
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		
		if parse_result == OK:
			var save_data = json.get_data()
			if typeof(save_data) == TYPE_DICTIONARY:
				balance = int(save_data.get("balance", balance))
				current_level = int(save_data.get("current_level", current_level))
				current_round = int(save_data.get("current_round", current_round))
				current_scene_state = save_data.get("current_scene_state", "main")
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
	saved_shop_offers = []
	player_deck = [
		"rs1", "bs1", "ys1", "ws1", "ybs1",
		"wys1", "wrs1", "brs1", "wrbs1", "ywrs1"
	]
	player_relics.clear()
