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
	var won_bee = GameManager.get_random_unlocked_bee()
	
	if won_bee != "":
		GameManager.player_relics.append(won_bee)
		print("Zdobyto nową pszczołę: " + GameManager.all_bees[won_bee]["bee_name"])
		GameManager.save_game()
	else:
		print("Gracz ma już odblokowane wszystkie pszczoły!")

func _on_next_level_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Shop.tscn")
