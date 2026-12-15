class_name BeeData extends Resource

enum EffectType {
	COLOR_FLAT,
	COLOR_MULT,
	GLOBAL_MULT,
	ROUND_START_GOLD 
}

@export var id: String = ""
@export var bee_name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var price: int = 250

@export_group("Modifier")
@export var effect_type: EffectType = EffectType.COLOR_FLAT
@export var target_color: String = ""
@export var value: float = 0.0
