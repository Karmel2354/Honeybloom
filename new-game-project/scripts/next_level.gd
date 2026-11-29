extends Control

func _ready() -> void:
	var benchmark_cost = GameManager.get_benchmark_cost(GameManager.current_level)
	
	$LevelLabel.text = "Level Completed: " + str(GameManager.current_level)
	$BenchmarkLabel.text = "Benchmark: " + str(benchmark_cost)
	GameManager.balance -= benchmark_cost
	$BalanceLabel.text = "Balance: " + str(GameManager.balance)
	
	if GameManager.balance < 0:
		get_tree().change_scene_to_file("res://scenes/GameOver.tscn")
		return
	
	$NextLevelButton.pressed.connect(_on_next_level_pressed)

func _on_next_level_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Shop.tscn")
