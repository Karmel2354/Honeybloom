class_name BeeData extends Resource

@export var id: String = ""
@export var bee_name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var price: int = 250

@export var modifiers: Array[BeeModifier] = []

@export_group("Legacy Single Modifier")
@export var effect_type: BeeModifier.EffectType = BeeModifier.EffectType.NONE
@export var target_color: String = ""
@export var value: float = 0.0

func get_all_modifiers() -> Array[BeeModifier]:
	var result: Array[BeeModifier] = []
	for mod in modifiers:
		if mod != null:
			result.append(mod)
	if result.is_empty() and effect_type != BeeModifier.EffectType.NONE:
		var legacy := BeeModifier.new()
		legacy.effect_type = effect_type
		legacy.target_color = target_color
		legacy.value = value
		result.append(legacy)
	return result
