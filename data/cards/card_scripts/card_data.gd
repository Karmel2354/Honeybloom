class_name CardData extends Resource


@export_group("Name")
@export var id: String = ""
@export var display_name: String = ""

@export_group("Gameplay")
@export var value: int = 0
@export var color_pattern: String = ""

@export_group("Shop")
@export var shop_cost: int = 200

@export_group("Atlas")
@export_range(0, 5) var sheet: int = 0
@export var column: int = 0
@export var row: int = 0

@export_group("Visuals")
@export var texture: Texture2D
