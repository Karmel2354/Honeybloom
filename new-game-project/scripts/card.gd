extends Button

signal card_selected(card)
var is_selected: bool = false

var card_name: String
var card_value: int

const BASE_WIDTH := 200.0
const BASE_HEIGHT := 234.0

func set_card(name: String, value: int, texture: Texture2D):
	card_name = name
	card_value = value

	$VBoxContainer/CardName.text = name
	$VBoxContainer/CardValue.text = str(value)
	$CardArt.texture = texture

func _ready():
	pressed.connect(_on_pressed)
	$HighlightBorder.visible = false
	custom_minimum_size = Vector2(BASE_WIDTH, BASE_HEIGHT)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		var target_width = round(size.y * (BASE_WIDTH / BASE_HEIGHT))
		if custom_minimum_size.x != target_width:
			custom_minimum_size.x = target_width

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		card_selected.emit(self)

func set_highlighted(active: bool) -> void:
	is_selected = active
	#$HighlightBorder.visible = active

func _on_pressed():
	card_selected.emit(self)
