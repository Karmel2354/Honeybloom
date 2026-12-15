extends TextureRect

var relic_id: String = ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func setup_from_id(id: String) -> void:
	relic_id = id
	var bee: BeeData = GameManager.get_bee(id)
	if bee:
		texture = bee.icon
		tooltip_text = bee.bee_name + "\n" + bee.description
