extends Node2D

func _ready() -> void:
	$EnemySpawner.all_waves_completed.connect(_on_all_waves_completed)

func _on_all_waves_completed() -> void:
	$LevelCompleteScreen.show_screen()
