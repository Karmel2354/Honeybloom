extends TextureRect

var relic_id: String = ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func setup(id: String, tex: Texture2D) -> void:
	relic_id = id
	texture = tex
	
	if GameManager.ALL_BEES.has(relic_id):
		var data = GameManager.ALL_BEES[relic_id]
		tooltip_text = data.get("name", relic_id) + "\n" + data.get("desc", "")
