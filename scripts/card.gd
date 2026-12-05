extends Button

signal card_selected(card)
var is_selected: bool = false

var card_name: String
var card_value: int
var card_cost: int
@onready var price_label = $PriceLabel

const BASE_WIDTH := 200.0
const BASE_HEIGHT := 234.0

func set_card(name: String, value: int, texture: Texture2D, cost: int = 0):
	card_name = name
	card_value = value
	card_cost = cost

	if has_node("VBoxContainer/CardName"):
		$VBoxContainer/CardName.text = name
	if has_node("VBoxContainer/CardValue"):
		$VBoxContainer/CardValue.text = str(value)
	if has_node("CardArt"):
		$CardArt.texture = texture
	
	if price_label:
		if card_cost > 0:
			price_label.text = "$" + str(card_cost)
			price_label.visible = true
		else:
			price_label.visible = false

func _ready():
	pressed.connect(_on_pressed)
	if has_node("HighlightBorder"):
		$HighlightBorder.visible = false
	custom_minimum_size = Vector2(BASE_WIDTH, BASE_HEIGHT)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		var target_width = round(size.y * (BASE_WIDTH / BASE_HEIGHT))
		if custom_minimum_size.x != target_width:
			custom_minimum_size.x = target_width

func set_highlighted(active: bool) -> void:
	is_selected = active
	if has_node("HighlightBorder"):
		$HighlightBorder.visible = active

func _on_pressed():
	card_selected.emit(self)
