extends Node2D

const NEXT_LEVEL_ARROW_SCENE = preload("res://scenes/NextLevelArrow.tscn")
const WALL_SCENE = preload("res://scenes/walls/wall.tscn")
const BULLET_PERMEABLE_WALL_SCENE = preload("res://scenes/walls/BulletPermeableWall.tscn")

func _ready() -> void:
	$EnemySpawner.level_completed.connect(_on_level_completed)
	$EnemySpawner.time_updated.connect($HUD.update_time_bar)
	_spawn_walls_for_current_level()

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
	_spawn_walls_for_current_level()

func _spawn_walls_for_current_level() -> void:
	for child in $WallsContainer.get_children():
		child.queue_free()

	var walls = StageManager.get_current_level_walls()
	for wall_data in walls:
		var scene_to_use = WALL_SCENE
		if wall_data.has("type") and wall_data["type"] == "permeable":
			scene_to_use = BULLET_PERMEABLE_WALL_SCENE

		var wall = scene_to_use.instantiate()
		wall.wall_size = wall_data["size"]
		$WallsContainer.add_child(wall)
		wall.global_position = wall_data["position"]
