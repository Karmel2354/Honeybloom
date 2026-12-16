extends Node

const SAVE_PATH := "user://savegame.json"
const BEES_FOLDER := "res://data/bees/"
const SAVE_VERSION := 1

const card_database: CardDatabase = preload("res://data/cards/CardDatabase.tres")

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
	card_database.initialize()
	_setup_benchmarks()
	load_all_bees()
	load_game()


func _setup_benchmarks() -> void:
	benchmarks.clear()

	benchmarks.append(50)
	benchmarks.append(350)
	benchmarks.append(850)

	for x in range(3, 50):
		benchmarks.append(450 * x - 50)


func get_card(card_id: String) -> CardData:
	return card_database.get_card(card_id)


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

			if not get_card(id) == null:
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
