extends Node2D

const NEXT_LEVEL_ARROW_SCENE = preload("res://scenes/NextLevelArrow.tscn")

func _ready() -> void:
	$EnemySpawner.level_completed.connect(_on_level_completed)
	$EnemySpawner.time_updated.connect($HUD.update_time_bar)

func _on_level_completed() -> void:
	if StageManager.is_last_level_of_stage():
		$LevelCompleteScreen.show_screen()
	else:
		call_deferred("_spawn_next_level_arrow")

func _spawn_next_level_arrow() -> void:
	var arrow = NEXT_LEVEL_ARROW_SCENE.instantiate()
	add_child(arrow)
	arrow.global_position = $EnemySpawner/SpawnBottom.global_position
	arrow.entered_by_player.connect(_on_arrow_entered)

func _on_arrow_entered() -> void:
	StageManager.advance_level()
	$EnemySpawner.start_level()
