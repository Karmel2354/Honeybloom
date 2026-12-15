extends Control

func _ready() -> void:
	var benchmark_cost = GameManager.get_benchmark_cost(GameManager.current_level)
	
	$LevelLabel.text = "Level Completed: " + str(GameManager.current_level)
	$BenchmarkLabel.text = "Benchmark: " + str(benchmark_cost)
	GameManager.balance -= benchmark_cost
	$BalanceLabel.text = "Nectar: " + str(GameManager.balance)
	
	if GameManager.balance < 0:
		get_tree().change_scene_to_file("res://scenes/GameOver.tscn")
		return
	
	$NextLevelButton.pressed.connect(_on_next_level_pressed)
	give_random_bee()
	GameManager.save_game()


func give_random_bee() -> void:
	var won_bee_id := GameManager.get_random_unlocked_bee()

	if won_bee_id.is_empty():
		print("Gracz ma już wszystkie pszczoły!")
		return

	var bee: BeeData = GameManager.get_bee(won_bee_id)

	if bee == null:
		return

	GameManager.player_relics.append(won_bee_id)

	print("Zdobyto nową pszczołę: " + bee.bee_name)
	GameManager.save_game()


func _on_next_level_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Shop.tscn")
