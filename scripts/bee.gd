extends Control

signal card_selected(bee)

var bee_id: String = ""
var is_selected: bool = false

@onready var bee_icon: TextureRect = $BeeIcon
@onready var price_label: Label = $PriceLabel
@onready var highlight_border: Control = $BeeIcon/HighlightBorder


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	highlight_border.visible = false


func setup_from_id(id: String) -> void:
	bee_id = id

	var bee: BeeData = GameManager.get_bee(id)

	if bee:
		bee_icon.texture = bee.icon
		tooltip_text = bee.bee_name + "\n" + bee.description


func setup_shop_offer(bee: BeeData, cost: int) -> void:
	bee_id = bee.id
	bee_icon.texture = bee.icon
	tooltip_text = bee.bee_name + "\n" + bee.description

	price_label.text = "$" + str(cost)
	price_label.visible = true


func set_highlighted(active: bool) -> void:
	is_selected = active
	highlight_border.visible = active


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			card_selected.emit(self)
