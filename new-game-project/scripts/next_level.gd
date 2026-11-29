extends Control

func _ready() -> void:
	$LevelLabel.text = "Level Completed: " + str(GameManager.current_level)
	$BenchmarkLabel.text = "Benchmark: " + str(GameManager.benchmark)
	GameManager.balance -= GameManager.benchmark
	$BalanceLabel.text = "Balance: " + str(GameManager.balance)
	
	if GameManager.balance < 0:
		get_tree().change_scene_to_file("res://scenes/GameOver.tscn")
		return
	
	$NextLevelButton.pressed.connect(_on_next_level_pressed)

func _on_next_level_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Shop.tscn")
