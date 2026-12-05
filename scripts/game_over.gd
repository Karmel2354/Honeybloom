extends Control

func _ready() -> void:
	$LevelLabel.text = "Lost on Level: " + str(GameManager.current_level)
	$RestartButton.pressed.connect(_on_restart_pressed)
	$QuitButton.pressed.connect(_on_quit_pressed)
	GameManager.clear_save()


func _on_restart_pressed() -> void:
	GameManager.balance = 0
	GameManager.current_level = 1
	GameManager.current_round = 1
	
	GameManager.player_deck = [
	"rs1", "bs1", "ys1", "ws1", "ybs1",
	"wys1", "wrs1", "brs1", "wrbs1", "ywrs1"
	]
	
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
