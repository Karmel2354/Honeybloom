@tool
extends EditorScript

const OUTPUT_DIR := "res://data/cards/"
const DATABASE_PATH := "res://data/cards/CardDatabase.tres"

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(OUTPUT_DIR)
	)

	var database := CardDatabase.new()
	database.master_sheets = GameManager.master_sheets

	var seen_ids: Dictionary = {}
	
	var game_manager = load("res://autoload/GameManager.gd").new()
	
	for raw_card in game_manager.all_cards:
		var card_id := str(raw_card["name"])

		if seen_ids.has(card_id):
			push_warning("Pominięto powtórzone ID: " + card_id)
			continue

		seen_ids[card_id] = true

		var card := CardData.new()
		card.id = card_id
		card.display_name = card_id
		card.value = int(raw_card["value"])
		card.sheet = int(raw_card.get("sheet", 0))
		card.column = int(raw_card["col"])
		card.row = int(raw_card["row"])
		card.color_pattern = _get_color_pattern(card_id)
		if card.id.ends_with("1"):
			card.shop_cost = 200
		elif card.id.ends_with("2"):
			card.shop_cost = 250
		elif card.id.ends_with("3"):
			card.shop_cost = 300

		var save_path := OUTPUT_DIR + card_id + ".tres"
		var error := ResourceSaver.save(card, save_path)

		if error != OK:
			push_error("Nie udało się zapisać karty: " + card_id)
			continue

		database.cards.append(card)

	var error := ResourceSaver.save(database, DATABASE_PATH)

	if error == OK:
		print("Migracja zakończona. Zapisano kart: ", database.cards.size())
	else:
		push_error("Nie udało się zapisać CardDatabase.")

func _get_color_pattern(card_id: String) -> String:
	var pattern := ""

	for character in card_id:
		if character in ["r", "b", "y", "w"]:
			pattern += character
		else:
			break

	return pattern
