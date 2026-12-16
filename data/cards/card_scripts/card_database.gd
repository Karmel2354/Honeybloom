class_name CardDatabase extends Resource

const CARD_WIDTH := 696
const CARD_HEIGHT := 822
const SPACING_X := 6.7
const SPACING_Y := 5.6

@export var master_sheets: Array[Texture2D] = []
@export var cards: Array[CardData] = []

var cards_by_id: Dictionary = {}


func initialize() -> void:
	cards_by_id.clear()

	for card in cards:
		if card == null:
			continue

		if card.id.is_empty():
			push_warning("Card without ID found.")
			continue

		if cards_by_id.has(card.id):
			push_error("Duplicate card ID: " + card.id)
			continue

		_setup_card_texture(card)
		cards_by_id[card.id] = card


func _setup_card_texture(card: CardData) -> void:
	if card.sheet < 0 or card.sheet >= master_sheets.size():
		push_error("Invalid atlas sheet for card: " + card.id)
		return

	var atlas = master_sheets[card.sheet]

	if atlas == null:
		push_error("Missing atlas for card: " + card.id)
		return

	var atlas_texture := AtlasTexture.new()
	atlas_texture.atlas = atlas

	var x := card.column * (CARD_WIDTH + SPACING_X)
	var y := card.row * (CARD_HEIGHT + SPACING_Y)

	atlas_texture.region = Rect2(
		x,
		y,
		CARD_WIDTH,
		CARD_HEIGHT
	)

	card.texture = atlas_texture


func get_card(card_id: String) -> CardData:
	return cards_by_id.get(card_id, null)


func get_all_cards() -> Array[CardData]:
	return cards.duplicate()
