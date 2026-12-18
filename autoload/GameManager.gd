extends Node

const SAVE_PATH := "user://savegame.json"
const BEES_FOLDER := "res://data/bees/"
const SAVE_VERSION := 1

const card_database: CardDatabase = preload("res://data/cards/CardDatabase.tres")

var current_level: int = 1
var current_round: int = 1
var balance: int = 0

var benchmarks: Array[int] = []

var player_bees: Array[String] = []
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


func has_bee(bee_id: String) -> bool:
	return bee_id in player_bees


func get_random_unlocked_bee() -> String:
	var pool: Array[String] = []

	for bee_id in all_bees.keys():
		if not has_bee(bee_id):
			pool.append(bee_id)

	if pool.is_empty():
		return ""

	pool.shuffle()
	return pool[0]


func _get_bee_modifiers(bee: BeeData) -> Array:
	if bee == null:
		return []

	var result: Array = []

	if "modifiers" in bee and typeof(bee.modifiers) == TYPE_ARRAY and not bee.modifiers.is_empty():
		for mod in bee.modifiers:
			if mod != null:
				result.append(mod)

	if result.is_empty() and "effect_type" in bee:
		var legacy_type = bee.effect_type
		var none_val := 0
		if "NONE" in BeeModifier.EffectType:
			none_val = BeeModifier.EffectType.NONE
		if legacy_type != none_val:
			result.append({
				"effect_type": legacy_type,
				"target_color": bee.target_color if "target_color" in bee else "",
				"value": bee.value if "value" in bee else 0.0
			})

	return result


func _mod_effect_type(mod) -> int:
	if typeof(mod) == TYPE_DICTIONARY:
		return int(mod.get("effect_type", -1))
	return int(mod.effect_type)


func _mod_target_color(mod) -> String:
	if typeof(mod) == TYPE_DICTIONARY:
		return str(mod.get("target_color", ""))
	return str(mod.target_color)


func _mod_value(mod) -> float:
	if typeof(mod) == TYPE_DICTIONARY:
		return float(mod.get("value", 0.0))
	return float(mod.value)


func get_max_played_cards() -> int:
	var limit := 3
	for bee_id in player_bees:
		var bee := get_bee(bee_id)
		for mod in _get_bee_modifiers(bee):
			if _mod_effect_type(mod) == BeeModifier.EffectType.PLAY_COUNT_DELTA:
				limit += int(_mod_value(mod))
	return max(1, limit)


func get_extra_draw_count() -> int:
	var extra := 0
	for bee_id in player_bees:
		var bee := get_bee(bee_id)
		for mod in _get_bee_modifiers(bee):
			if _mod_effect_type(mod) == BeeModifier.EffectType.DRAW_COUNT_DELTA:
				extra += int(_mod_value(mod))
	return extra


func get_turn_flat_modifier() -> int:
	var delta := 0
	for bee_id in player_bees:
		var bee := get_bee(bee_id)
		for mod in _get_bee_modifiers(bee):
			if _mod_effect_type(mod) == BeeModifier.EffectType.FLAT_TURN_DELTA:
				delta += int(_mod_value(mod))
	return delta


func get_color_flat_bonus(color_key: String) -> int:
	var bonus := 0
	for bee_id in player_bees:
		var bee := get_bee(bee_id)
		for mod in _get_bee_modifiers(bee):
			if _mod_effect_type(mod) == BeeModifier.EffectType.COLOR_FLAT and _mod_target_color(mod) == color_key:
				bonus += int(_mod_value(mod))
	return bonus


func get_color_mult_bonus(color_key: String) -> float:
	var mult := 1.0
	for bee_id in player_bees:
		var bee := get_bee(bee_id)
		for mod in _get_bee_modifiers(bee):
			if _mod_effect_type(mod) == BeeModifier.EffectType.COLOR_MULT and _mod_target_color(mod) == color_key:
				mult *= _mod_value(mod)
	return mult


func get_global_mult_bonus() -> float:
	var mult := 1.0
	for bee_id in player_bees:
		var bee := get_bee(bee_id)
		for mod in _get_bee_modifiers(bee):
			if _mod_effect_type(mod) == BeeModifier.EffectType.GLOBAL_MULT:
				mult *= _mod_value(mod)
	return mult


func get_round_start_gold_bonus() -> int:
	var bonus := 0
	for bee_id in player_bees:
		var bee := get_bee(bee_id)
		for mod in _get_bee_modifiers(bee):
			if _mod_effect_type(mod) == BeeModifier.EffectType.ROUND_START_GOLD:
				bonus += int(_mod_value(mod))
	return bonus


func has_best_color_only() -> bool:
	for bee_id in player_bees:
		var bee := get_bee(bee_id)
		for mod in _get_bee_modifiers(bee):
			if _mod_effect_type(mod) == BeeModifier.EffectType.BEST_COLOR_ONLY:
				return true
	return false


func has_skip_for_double() -> bool:
	for bee_id in player_bees:
		var bee := get_bee(bee_id)
		for mod in _get_bee_modifiers(bee):
			if _mod_effect_type(mod) == BeeModifier.EffectType.SKIP_FOR_DOUBLE:
				return true
	return false


func has_extra_turn_on_empty() -> bool:
	for bee_id in player_bees:
		var bee := get_bee(bee_id)
		for mod in _get_bee_modifiers(bee):
			if _mod_effect_type(mod) == BeeModifier.EffectType.EXTRA_TURN_EMPTY:
				return true
	return false


func get_nectar_gain_multiplier() -> float:
	var mult := 1.0
	for bee_id in player_bees:
		var bee := get_bee(bee_id)
		for mod in _get_bee_modifiers(bee):
			if _mod_effect_type(mod) == BeeModifier.EffectType.NECTAR_GAIN_PCT:
				mult *= (1.0 + _mod_value(mod) / 100.0)
	return max(0.0, mult)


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
		"player_bees": player_bees,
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

	var saved_bees = save_data.get("player_bees", [])

	if typeof(saved_bees) == TYPE_ARRAY:
		player_bees.clear()

		for bee_id in saved_bees:
			var id := str(bee_id)

			if all_bees.has(id) and id not in player_bees:
				player_bees.append(id)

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
	player_bees.clear()

	player_deck = [
		"rs1", "bs1", "ys1", "ws1", "ybs1",
		"wys1", "wrs1", "brs1", "wrbs1", "ywrs1"
	]
