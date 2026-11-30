extends TextureRect

func setup(relic_name: String, new_texture: Texture2D) -> void:
	self.texture = new_texture
	match relic_name:
		"tax_shield":
			tooltip_text = "Podatkowa Tarcza: Koszt benchmarku -10%"
		"lucky_draw":
			tooltip_text = "Szczęśliwa Ręka: Limit kart na ręce +1"
		"golden_coin":
			tooltip_text = "Złota Moneta: +50 złota na starcie poziomu"
		_:
			tooltip_text = relic_name
