extends Control

func _ready() -> void:
	$BalanceLabel.text = "Balance: " + str(GameManager.balance)
	$LevelLabel.text = "Level Completed: " + str(GameManager.current_level)
	
	$NextLevelButton.pressed.connect(_on_next_level_pressed)

func _on_next_level_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Shop.tscn")
